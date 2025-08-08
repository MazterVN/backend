defmodule ServiceApp.Resources.Payment do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshPaperTrail.Resource
    ]

  require Ash.Query

  postgres do
    table "payments"
    repo Sms.Repo

    references do
      reference :subscription, on_update: :update
    end
  end

  graphql do
    type :payments

    queries do
      list :list_payments, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read, :destroy, :create, :update]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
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
    attribute :amount, :float, public?: true
    attribute :due_amount, :float, public?: true
    attribute :note, :string, public?: true
    attribute :paid_date, :utc_datetime_usec, public?: true
    attribute :paid_at, :utc_datetime_usec, public?: true

    attribute :type, :atom do
      constraints one_of: [:paid, :indebted]
      allow_nil? false
    end

    attribute :deleted_at, :integer, default: 0
    timestamps(public?: true)
  end

  relationships do
    belongs_to :subscription, ServiceApp.Resources.Subscription do
      public? true
    end
  end
end
