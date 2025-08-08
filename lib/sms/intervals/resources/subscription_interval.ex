defmodule IntervalApp.Resources.SubscriptionInterval do
  use Ash.Resource,
    domain: IntervalApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  alias AshGraphql.Types

  postgres do
    table "subscription_intervals"
    repo Sms.Repo
  end

  graphql do
    type :subscription_intervals

    queries do
      list :list_subscription_intervals, :list
      get :edit_subscription_interval, :edit
    end

    mutations do
      create :create_upsert_subscription_interval, :create_upsert
    end
  end

  code_interface do
    define :create
    define :update
    define :edit, args: [:id]
    define :get, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    read :get do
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
    attribute :mode, Types.IntervalMode, allow_nil?: false, public?: true
    attribute :day, :integer, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end

  calculations do
    calculate :day_calc, :string, expr(day <> ""), public?: true
  end
end
