defmodule ExchangeApp.Resources.Currency do
  use Ash.Resource,
    domain: ExchangeApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query

  postgres do
    table "currencies"
    repo Sms.Repo
  end

  graphql do
    type :currencies

    queries do
      list :list_currencies, :list
      get :edit_currency, :edit
    end

    mutations do
      create :create_upsert_currency, :create_upsert
    end
  end

  code_interface do
    define :create
    define :update
    define :get, args: [:id]
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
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

    attribute :symbol, AshGraphql.Types.CurrencySymbol do
      allow_nil? false
      public? true
    end

    attribute :flag, :string do
      allow_nil? false
      public? true
    end
  end
end
