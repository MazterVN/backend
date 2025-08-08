defmodule ServiceApp.Resources.Service do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Resource.Preparation.Builtins

  postgres do
    table "services"
    repo Sms.Repo
  end

  graphql do
    type :services

    queries do
      list :list_services, :list
      get :edit_service, :edit
    end

    mutations do
      create :create_related_service, :create_related
      update :update_related_service, :update_related
      create :create_related_upsert_service, :create_related_upsert
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :update_service_fee
    define :get, args: [:id]
    define :edit, args: [:id]
    define :edit_for_service_fee, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      prepare build(sort: [inserted_at: :desc])

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    create :create_related_upsert do
      upsert? true
      argument :service_details, {:array, :map}, allow_nil?: false
      argument :service_fees, {:array, :map}, allow_nil?: false
      change manage_relationship(:service_details, type: :direct_control)
      change manage_relationship(:service_fees, type: :direct_control)
    end

    create :create_related do
      argument :service_details, {:array, :map}, allow_nil?: false
      argument :service_fees, {:array, :map}, allow_nil?: false
      change manage_relationship(:service_details, type: :direct_control)
      change manage_relationship(:service_fees, type: :direct_control)
    end

    update :update_related do
      argument :service_details, {:array, :map}, allow_nil?: false
      argument :service_fees, {:array, :map}, allow_nil?: false
      change manage_relationship(:service_details, type: :direct_control)
      change manage_relationship(:service_fees, type: :direct_control)
    end

    update :update_service_fee do
      argument :service_fees, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:service_fees, type: :direct_control)
    end

    read :get do
      prepare build(load: [:service_details, :service_fees])
      get? true
      get_by :id
    end

    read :edit do
      prepare build(load: [:service_details, :service_fees])
      get? true
      get_by :id
    end

    read :edit_for_service_fee do
      prepare build(load: [service_fees: [:undeletable_calc]])
      get? true
      get_by :id
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :begins_at, :date, public?: true
    attribute :ends_at, :date, public?: true
    attribute :description, :string, public?: true
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :type, __MODULE__.Dsl.Attributes.Type, allow_nil?: false, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    has_one :study_year_km, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter language: :km
    end

    has_one :study_year_en, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter language: :en
    end

    has_many :service_details, ServiceApp.Resources.ServiceDetail, public?: true

    has_many :service_fees, ServiceApp.Resources.ServiceFee, public?: true, domain: ServiceApp.Api

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :service_type
      public? true
    end
  end

  calculations do
    calculate :study_year_localized, :string do
      calculation expr(study_year.value)
      public? true
    end

    calculate :localized_type, :string, expr(i18n_type.localized.name), public?: true

    calculate :begins_at_format_calc,
              :string,
              expr(""),
              public?: true

    calculate :ends_at_format_calc,
              :string,
              expr(""),
              public?: true

    calculate :last_expires_at_calc, :date, expr(begins_at), public?: true
  end
end
