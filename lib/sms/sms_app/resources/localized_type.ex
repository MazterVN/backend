defmodule SmsApp.Resources.LocalizedType do
  alias AshGraphql.Types

  use Ash.Resource,
    domain: SmsApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "localized_types"
    repo Sms.Repo

    references do
      reference :localized_type, on_update: :update
    end
  end

  identities do
    identity :unique, [:namespace, :language, :name, :localized_type_id]
  end

  graphql do
    type :localized_types

    queries do
      list :list_localized_type, :list
    end
  end

  code_interface do
    define :seed_type
    define :create_related_upsert
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      filter expr(is_nil(localized_type_id))

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    create :create_related_upsert do
      upsert? true
      upsert_fields [:id, :namespace]
      argument :localized_types, {:array, :map}, allow_nil?: false
      change manage_relationship(:localized_types, type: :direct_control)
    end

    create :create_upsert do
      upsert? true
      upsert_fields [:namespace, :value]
      upsert_identity :unique
    end

    action :seed_type, :boolean do
      transaction? true
      run __MODULE__.Dsl.Actions.SeedType
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true, type: :string
    attribute :value, :atom, public?: true
    attribute :namespace, __MODULE__.Dsl.Attributes.Namespace, allow_nil?: false, public?: true
    attribute :language, Types.Language, allow_nil?: false, public?: true
    attribute :name, :string, public?: true, allow_nil?: false
    timestamps(public?: true)
  end

  relationships do
    belongs_to :localized_type, __MODULE__ do
      attribute_type :atom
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

    has_many :localized_types, __MODULE__ do
      public? true
    end
  end

  calculations do
    calculate :value_upper, :string, expr(fragment("UPPER(?)", value)), public?: true
    calculate :text, :string, expr(localized.name), public?: true
    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
  end
end
