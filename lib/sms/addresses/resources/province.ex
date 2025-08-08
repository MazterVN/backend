defmodule AddressApp.Resources.Province do
  use Ash.Resource,
    domain: AddressApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "provinces"
    repo Sms.Repo

    references do
      reference :province, on_update: :update
    end
  end

  identities do
    # When not is_nill(province_id) -> true | false
    identity :unique, [:language, :name, :province_id]
  end

  graphql do
    type :provinces

    queries do
      list :list_provinces, :list
      get :edit_province, :edit
    end

    mutations do
      create :create_related_province, :create_related
      update :update_related_province, :update_related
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
      prepare Helper.Datamanager
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      filter expr(is_nil(province_id))
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      prepare build(load: [:provinces])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:provinces])
      get? true
      get_by :id
    end

    update :update_related do
      argument :provinces, {:array, :map}, allow_nil?: false
      change manage_relationship(:provinces, type: :direct_control)
    end

    create :create_related do
      argument :provinces, {:array, :map}, allow_nil?: false
      change manage_relationship(:provinces, type: :direct_control)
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
    belongs_to :province, __MODULE__ do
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

    has_many :provinces, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true

    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
  end

  aggregates do
    count :total, :provinces, public?: true
  end
end
