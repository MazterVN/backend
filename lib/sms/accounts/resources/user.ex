defmodule AccountApp.Resources.User do
  use Ash.Resource,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource],
    notifiers: [Ash.Notifier.PubSub],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query

  alias AshGraphql.Types

  postgres do
    table "users"
    repo Sms.Repo
  end

  identities do
    identity :unique_email_or_phone, [:email_or_phone]
  end

  graphql do
    type :users

    queries do
      list :list_users, :list
      read_one :user_login, :login
      read_one :user_logout, :logout
      read_one :get_authenticated, :get_authenticated
      get :get_user, :get_user
      get :edit_user, :edit
      action :current_user_datetime, :current_datetime
    end

    mutations do
      update :assign_student, :assign_student
      update :update_related_user, :update_related
      update :request_user_deletion, :request_deletion
      update :cancel_user_deletion, :cancel_deletion
      create :sign_in, :sign_in, hide_inputs: [:id, :email_or_phone]
    end
  end

  code_interface do
    define :update_telegram_chat_id, args: [:telegram_chat_id]
    define :edit, args: [:id]
    define :get_by_student, args: [:student_id]
    define :get_one, args: [:id], action: :edit
    define :for_authentication, args: [:id], action: :for_authentication
    define :sign_in
    define :read_one
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update]

    update :update_related do
      argument :user_roles, {:array, :map}, allow_nil?: false
      change manage_relationship(:user_roles, type: :direct_control)
    end

    update :assign_student do
      argument :student_id, :uuid
      argument :user_roles, {:array, :map}, default: []
      change &AccountApp.Resources.User.Action.assign_student/2
      change manage_relationship(:user_roles, type: :direct_control)
    end

    update :request_deletion do
      change __MODULE__.Dsl.Actions.RequestDeletion.Changes.AssignDeletionInformation
    end

    update :cancel_deletion do
      change __MODULE__.Dsl.Actions.CancelDeletion.Changes.RemoveDeletionScheduledAt
    end

    read :logout do
      get? true
      prepare build(filter: [id: ""])
    end

    read :login do
      get? true
      prepare build(load: [:email_or_phone, :permissions])
      prepare __MODULE__.Dsl.Actions.Login.Preparations.GetUserFromContext
      prepare __MODULE__.Dsl.Actions.Login.Preparations.AssignCookieToken
    end

    read :edit do
      get_by :id
      prepare build(load: [:email_or_phone, :user_roles])
    end

    read :get_user do
      get? true
      get_by :id
      prepare build(load: [:email_or_phone, :profile])
    end

    read :for_authentication do
      get? true
      get_by :id
      prepare build(load: [:permissions])
    end

    read :get_by_student do
      get_by :student_id
    end

    read :read_one do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      prepare build(load: [:email_or_phone])
      get? true
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    create :sign_in do
      accept [:id]
      argument :access_token, :string, allow_nil?: false
      upsert? true
      upsert_identity :unique_email_or_phone
      change __MODULE__.Dsl.Actions.SignIn.Changes.WithToken
    end

    read :get_authenticated do
      get? true
      argument :access_token, :string, allow_nil?: false
      prepare __MODULE__.Dsl.Actions.GetAuthenticated.Preparations.WithToken
    end

    update :update_telegram_chat_id do
      argument :telegram_chat_id, :string
      change set_attribute(:telegram_chat_id, arg(:telegram_chat_id))
    end

    action :current_datetime, :utc_datetime do
      run __MODULE__.Dsl.Actions.CurrentDatetime
    end
  end

  policies do
    bypass Sms.AuthenticationInteraction do
      authorize_if always()
    end

    bypass action([:current_datetime, :sign_in, :get_authenticated]) do
      authorize_if always()
    end

    policy always() do
      authorize_if Sms.RoleAccess
    end
  end

  pub_sub do
    module SmsWeb.Endpoint
    prefix "users"
    publish_all :update, ["all-change", :id]
    publish_all :create, ["all-change", :id]
  end

  attributes do
    uuid_primary_key :id, writable?: true, type: :string

    attribute :email_or_phone, :string do
      allow_nil? false
      public? true
    end

    attribute :provider, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :phone, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :full_name, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :telegram_chat_id, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :picture, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :s3_picture, :string do
      constraints trim?: true, allow_empty?: false
      public? true
    end

    attribute :super_user, :boolean, default: false, public?: true, allow_nil?: false

    attribute :active, :boolean, default: false, public?: true, allow_nil?: false

    attribute :bucket, :string, public?: true

    attribute :bucket_folder, :string, public?: true

    attribute :deletion_scheduled_at, :utc_datetime, public?: true
    attribute :deletion_request_count, :integer, default: 0, public?: true

    timestamps(public?: true)
  end

  relationships do
    has_one :current_study_year, GradeApp.Resources.CurrentStudyYear do
      no_attributes? true
      from_many? true
      public? true
    end

    belongs_to :employee, EmployeeApp.Resources.Employee do
      public? true
    end

    belongs_to :student, StudentApp.Resources.Student do
      public? true
    end

    has_many :user_roles, AccountApp.Resources.UserRole, public?: true

    many_to_many :roles, AccountApp.Resources.Role do
      through AccountApp.Resources.UserRole
      source_attribute_on_join_resource :user_id
      destination_attribute_on_join_resource :role_id
      public? true
    end
  end

  calculations do
    calculate :current_study_year_id, :uuid, expr(current_study_year.study_year_id), public?: true

    calculate :permissions, {:array, :map}, PermissionCalc, public?: true

    calculate :profile, :string do
      calculation expr(fragment("COALESCE(?, ?)", s3_picture, picture))
      public? true
    end

    calculate :localized_deletion_scheduled_at, :string do
      calculation expr(deletion_scheduled_at)
      public? true
    end

    calculate :language, Types.Language, expr("km"), public?: true
    calculate :tz, :string, expr("Asia/Phnom_Penh"), public?: true
  end

  aggregates do
    list :permission_resources, [:user_roles, :role, :permissions], :resource
    list :permission_actions, [:user_roles, :role, :permissions], :action
  end
end
