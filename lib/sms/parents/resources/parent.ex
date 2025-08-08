defmodule ParentApp.Resources.Parent do
  use Ash.Resource,
    domain: ParentApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource]

  # Module attributes
  postgres do
    table "parents"
    repo Sms.Repo
  end

  graphql do
    type :parents

    queries do
      list :list_parents, :list
      get :edit_parent, :edit
    end

    mutations do
      create :create_upsert_parent, :create_upsert
    end
  end

  code_interface do
    define :create
    define :update
    define :get, args: [:id]
    define :edit, args: [:id]
    define :read_children, args: [:id]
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
        default_limit 100
      end
    end

    read :get do
      get? true
      get_by :id
    end

    read :edit do
      get? true
      get_by :id
    end

    read :read_children do
      prepare build(load: [students: :profile])
      get? true
      get_by :id
    end

    create :create_upsert do
      upsert? true
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :latin, :string, allow_nil?: false, public?: true
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :tel, :string, allow_nil?: false, public?: true
    attribute :type, __MODULE__.Dsl.Attributes.Type, allow_nil?: false, public?: true
    attribute :job, __MODULE__.Dsl.Attributes.Job, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :student_parents, StudentApp.Resources.StudentParent do
      public? true
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :parent_type
      public? true
    end

    has_one :i18n_job, SmsApp.Resources.LocalizedType do
      source_attribute :job
      destination_attribute :value
      filter namespace: :job_type
      public? true
    end

    many_to_many :students, StudentApp.Resources.Student do
      through StudentApp.Resources.StudentParent
      source_attribute_on_join_resource :parent_id
      destination_attribute_on_join_resource :student_id
      public? true
    end

    has_many :student_services, ServiceApp.Resources.StudentService do
      no_attributes? true
      filter expr(student_parent.parent_id == parent(id))

      filter expr(
               is_nil(type(^context(:is_active), :boolean)) or is_active == ^context(:is_active)
             )

      public? true
    end
  end

  calculations do
    calculate :name_calc, :string do
      calculation expr(
                    name <>
                      " / " <>
                      i18n_type.name_localized <> " / " <> i18n_job.name_localized <> " / " <> tel
                  )

      public? true
    end

    calculate :name_localized, :string do
      calculation expr(
                    name <>
                      " / " <>
                      i18n_type.name_localized <> " / " <> i18n_job.name_localized <> " / " <> tel
                  )

      public? true
    end

    calculate :localized_type, :string do
      calculation expr(i18n_type.name_localized)
      public? true
    end

    calculate :localized_job, :string do
      calculation expr(i18n_job.name_localized)
      public? true
    end

    calculate :job_km, :string do
      calculation expr(i18n_job.name_km)
      public? true
    end

    calculate :job_en, :string do
      calculation expr(i18n_job.name_en)
      public? true
    end
  end
end
