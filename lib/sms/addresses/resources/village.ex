defmodule AddressApp.Resources.Village do
  use Ash.Resource,
    domain: AddressApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  alias AshGraphql.Types

  alias AddressApp.Resources.Commune

  postgres do
    table "villages"
    repo Sms.Repo

    references do
      reference :commune, on_update: :update
      reference :village, on_update: :update
    end
  end

  identities do
    # When not is_nill(village_id) -> true | false
    identity :unique, [:language, :name, :commune_id, :village_id]
    # When not is_nill(village_id) -> true | false
    identity :unique_language, [:language, :village_id]
  end

  graphql do
    type :villages

    queries do
      list :list_villages, :list
      get :edit_village, :edit
    end

    mutations do
      create :create_related_village, :create_related
      update :update_related_village, :update_related
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :get, args: [:id]
    define :edit, args: [:id]
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]

    read :read_by_language do
      argument :language, Types.Language
      prepare Helper.Datamanager
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      filter expr(is_nil(village_id))
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    create :create_related do
      argument :villages, {:array, :map}, allow_nil?: false
      change manage_relationship(:villages, type: :direct_control)
    end

    update :update_related do
      argument :villages, {:array, :map}, allow_nil?: false
      change manage_relationship(:villages, type: :direct_control)
    end

    read :get do
      prepare build(load: [:commune, :villages])
      get? true
      get_by :id
    end

    read :edit do
      prepare build(load: [:commune, :villages])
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
    attribute :language, Types.Language, allow_nil?: false, public?: true
    attribute :name, :string, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :village, __MODULE__ do
      public? true
    end

    belongs_to :commune, Commune do
      allow_nil? false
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

    has_one :commune_km, Commune do
      source_attribute :commune_id
      destination_attribute :commune_id
      filter language: :km
      public? true
    end

    has_one :commune_en, Commune do
      source_attribute :commune_id
      destination_attribute :commune_id
      filter language: :en
      public? true
    end

    has_one :commune_localized, Commune do
      source_attribute :commune_id
      destination_attribute :commune_id
      filter expr(language == ^context(:language))
      public? true
    end

    has_many :villages, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :address_name, :string do
      calculation expr(value <> " / " <> commune.name_calc)
      public? true
    end

    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true

    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
  end
end
