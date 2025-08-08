defmodule ServiceApp.Resources.StudentServiceLog do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ]

  postgres do
    table "student_service_logs"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"

    references do
      reference :student_service, on_update: :update
    end
  end

  identities do
    identity :unique, [:student_service_id, :date, :type], where: expr(is_nil(archived_at))
  end

  graphql do
    type :student_service_logs

    queries do
      list :list_student_service_logs, :list
      get :edit_student_service_log, :edit
    end

    mutations do
      create :create_related_upsert_student_service_log, :create_related_upsert
    end
  end

  archive do
    archive_related([:reasons])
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:student_service_log_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  code_interface do
    define :create_related_upsert
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 500
        max_page_size 500
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    create :create_related_upsert do
      upsert? true
      argument :reasons, {:array, :map}
      change manage_relationship(:reasons, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :date, :date, allow_nil?: false, public?: true
    attribute :type, __MODULE__.Dsl.Attributes.Type, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      public? true
      allow_nil? false
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :student_service_log_type
      public? true
    end

    has_many :reasons, ServiceApp.Resources.StudentServiceLogReason do
      public? true
    end
  end

  calculations do
    calculate :calc_name, :string, expr(reason_names), public?: true
    calculate :type_value, :string, expr(i18n_type.localized.name), public?: true
  end

  aggregates do
    list :reason_names, :reasons, :name_calc, public?: true, default: []
  end
end
