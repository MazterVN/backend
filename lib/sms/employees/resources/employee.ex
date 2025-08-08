defmodule EmployeeApp.Resources.Employee do
  use Ash.Resource,
    domain: EmployeeApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias AshGraphql.Types

  alias Sms.Resources.Dsl.Attributes.Gender, as: GenderType

  postgres do
    table "employees"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:name, :dob, :tel, :type], where: expr(is_nil(archived_at))
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      public?: true,
      domain: AccountApp.Api,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:employee_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :employees

    queries do
      list :list_employees, :list
      get :edit_employee, :edit
    end

    mutations do
      create :create_upsert_employee, :create_upsert
    end
  end

  code_interface do
    define :edit, args: [:id]
    define :update
  end

  actions do
    default_accept :*

    defaults [:create, :update, :destroy]

    read :read do
      primary? true
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    create :create_upsert do
      upsert? true
    end

    read :bulk_update_keyset do
      pagination do
        keyset? true
      end
    end
  end

  policies do
    policy action_type(:read) do
      authorize_if always()
    end

    policy action_type(:create) do
      authorize_if Sms.RoleAccess
    end

    policy action_type(:update) do
      authorize_if Sms.RoleAccess
    end

    policy action_type(:destroy) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :name, :string,
      allow_nil?: false,
      constraints: [trim?: true, allow_empty?: false],
      public?: true

    attribute :latin, :string,
      allow_nil?: false,
      constraints: [trim?: true, allow_empty?: false],
      public?: true

    attribute :gender, GenderType, allow_nil?: false, public?: true
    attribute :dob, :date, allow_nil?: false, public?: true

    attribute :tel, :string,
      allow_nil?: false,
      constraints: [trim?: true, allow_empty?: false],
      public?: true

    attribute :type, Types.EmployeeRole do
      allow_nil? false
      public? true
    end

    timestamps(public?: true)
  end

  relationships do
    has_one :i18n_gender, SmsApp.Resources.LocalizedType do
      source_attribute :gender
      destination_attribute :value
      filter namespace: :gender_type
      public? true
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :employee_role_type
      public? true
    end
  end

  calculations do
    calculate :localized_gender, :string do
      calculation expr(i18n_gender.name_localized)
      public? true
    end

    calculate :localized_type, :string do
      calculation expr(i18n_type.name_localized)
      public? true
    end

    calculate :employee_calc, :string do
      calculation expr(name <> "(#{localized_gender})" <> " - " <> localized_type <> " - " <> tel)
      public? true
    end
  end
end
