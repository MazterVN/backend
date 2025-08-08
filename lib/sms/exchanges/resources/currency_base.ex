defmodule ExchangeApp.Resources.CurrencyBase do
  use Ash.Resource,
    domain: ExchangeApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query

  postgres do
    table "currency_bases"
    repo Sms.Repo

    references do
      reference :currency, on_update: :update
    end
  end

  graphql do
    type :currency_bases

    queries do
      list :list_currency_bases, :list
      get :edit_currency_base, :edit
    end

    mutations do
      create :create_upsert_currency_base, :create_upsert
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

    create :create_related do
      argument :currency_rates, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:currency_rates, type: :direct_control)
    end

    update :update_related do
      argument :currency_rates, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:currency_rates, type: :direct_control)
    end

    read :get do
      prepare build(load: [:currency, :currency_rates])
      get? true
      get_by :id
    end

    read :edit do
      prepare build(load: [:currency, :currency_rates])
      get? true
      get_by :id
    end

    create :create_upsert do
      upsert? true

      argument :currency_rates, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:currency_rates, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end

  relationships do
    belongs_to :currency, ExchangeApp.Resources.Currency do
      public? true
      allow_nil? false
    end

    has_many :currency_rates, ExchangeApp.Resources.CurrencyRate, public?: true
  end
end
