defmodule ServiceApp.Resources.ServiceName do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "service_names"
    repo Sms.Repo

    references do
      reference :service_name, on_update: :update, on_delete: :delete
    end
  end

  identities do
    # When not is_nill(service_name_id) -> true | false
    identity :unique, [:language, :name, :service_name_id]
  end

  graphql do
    type :service_names

    queries do
      list :list_service_names, :list
      get :edit_service_name, :edit
    end

    mutations do
      create :create_related_service_name, :create_related
      update :update_related_service_name, :update_related
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :edit, args: [:id]
    define :get, args: [:id]
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]

    read :read_by_language do
      argument :language, Types.Language
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      filter expr(is_nil(service_name_id))
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 2000
      end
    end

    read :edit do
      prepare build(load: [:service_names])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:service_names])
      get? true
      get_by :id
    end

    update :update_related do
      argument :service_names, {:array, :map}, allow_nil?: false
      change manage_relationship(:service_names, type: :direct_control)
    end

    create :create_related do
      argument :service_names, {:array, :map}, allow_nil?: false
      change manage_relationship(:service_names, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :language, Types.Language, allow_nil?: false, public?: true
    attribute :name, :string, public?: true, allow_nil?: false
    timestamps(public?: true)
  end

  relationships do
    belongs_to :service_name, __MODULE__ do
      public? true
    end

    has_one :service_detail, ServiceApp.Resources.ServiceDetail do
      source_attribute :id
      destination_attribute :service_name_id
      public? true
    end

    has_one :localized, __MODULE__ do
      filter expr(language == ^context(:language))
      public? true
    end

    has_one :in_km, __MODULE__ do
      filter expr(language == :km)
      public? true
    end

    has_one :in_en, __MODULE__ do
      filter expr(language == :en)
      public? true
    end

    has_one :i18n_language, SmsApp.Resources.LocalizedType do
      source_attribute :language
      destination_attribute :value
      filter namespace: :language_type
      public? true
    end

    has_many :service_names, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
    calculate :km_value, :string, expr(in_km.name), public?: true
    calculate :en_value, :string, expr(in_en.name), public?: true

    # Standard
    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
  end
end
