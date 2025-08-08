defmodule StudentApp.Resources.StudentAddress do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  # Module attributes
  postgres do
    table "student_addresses"
    repo Sms.Repo

    references do
      reference :village, on_update: :update
    end
  end

  graphql do
    type :student_addresses

    queries do
      list :list_student_addresses, :list
    end
  end

  resource do
    require_primary_key? false
  end

  code_interface do
    define :read
    define :edit, args: [:id]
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
        default_limit 200
      end
    end

    read :get_by_student_id do
      argument :student_id, :uuid, allow_nil?: false
      filter expr(student_id == ^arg(:student_id))
    end

    read :edit do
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
    attribute :type, AddressApp.Resources.Dsl.Attributes.Type, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student, StudentApp.Resources.Student do
      allow_nil? false

      public? true
    end

    belongs_to :village, AddressApp.Resources.Village do
      allow_nil? false
      read_action :read_by_language
      public? true
    end

    has_one :commune, AddressApp.Resources.Commune do
      no_attributes? true
      filter expr(id == parent(village.commune_id))
      allow_nil? false
      public? true
    end

    has_one :district, AddressApp.Resources.District do
      no_attributes? true
      filter expr(id == parent(commune.district_id))
      allow_nil? false
      public? true
    end

    has_one :province, AddressApp.Resources.Province do
      no_attributes? true
      filter expr(id == parent(district.province_id))
      allow_nil? false
      public? true
    end

    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    has_one :village_km, AddressApp.Resources.Village do
      source_attribute :village_id
      destination_attribute :village_id
      filter language: :km
      public? true
    end

    has_one :village_en, AddressApp.Resources.Village do
      source_attribute :village_id
      destination_attribute :village_id
      filter language: :en
      public? true
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :address_type
      public? true
    end
  end

  calculations do
    calculate :village_name, :string, expr(village.name_localized), public?: true
    calculate :village_name_km, :string, expr(village.name_km), public?: true
    calculate :village_name_en, :string, expr(village.name_en), public?: true
    calculate :commune_name, :string, expr(village.commune.name_localized), public?: true
    calculate :commune_name_km, :string, expr(village_km.commune_km.name), public?: true
    calculate :commune_name_en, :string, expr(village_en.commune_en.name), public?: true

    calculate :district_name, :string, expr(village.commune.district.name_localized),
      public?: true

    calculate :district_name_km, :string, expr(village_km.commune_km.district_km.name),
      public?: true

    calculate :district_name_en, :string, expr(village_en.commune_en.district_en.name),
      public?: true

    calculate :province_name,
              :string,
              expr(village.commune.district.province.name_localized),
              public?: true

    calculate :province_name_km,
              :string,
              expr(village_km.commune_km.district_km.province_km.name),
              public?: true

    calculate :province_name_en,
              :string,
              expr(village_en.commune_en.district_en.province_en.name),
              public?: true

    calculate :address,
              :string,
              expr(
                village_name <>
                  "/" <> commune_name <> "/" <> district_name <> "/" <> province_name
              ),
              public?: true
  end

  calculations do
    calculate :localized_type, :string do
      calculation expr(i18n_type.name_localized)
      public? true
    end
  end
end
