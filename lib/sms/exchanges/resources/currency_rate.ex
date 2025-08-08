defmodule ExchangeApp.Resources.CurrencyRate do
  use Ash.Resource,
    domain: ExchangeApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query

  postgres do
    table "currency_rates"
    repo Sms.Repo

    references do
      reference :currency, on_update: :update
      reference :currency_base, on_update: :update
    end
  end

  graphql do
    type :currency_rates

    queries do
      list :list_currency_rates, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :rate, :float, allow_nil?: false, public?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end

  relationships do
    belongs_to :currency, ExchangeApp.Resources.Currency do
      public? true
      allow_nil? false
    end

    belongs_to :currency_base, ExchangeApp.Resources.CurrencyBase do
      public? true
      allow_nil? false
    end
  end
end
