defmodule ServiceApp.Resources.ServiceFee do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias ServiceApp.Resources.{Service, Subscription}

  postgres do
    table "service_fees"
    repo Sms.Repo

    references do
      reference :service, on_update: :update
    end
  end

  graphql do
    type :service_fees

    queries do
      list :list_service_fees, :list
    end
  end

  code_interface do
    define :create
    define :update
    define :list_by_service, args: [:service_id]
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

    read :list_by_service do
      argument :service_id, :string, allow_nil?: false
      filter expr(service_id == ^arg(:service_id))
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :month_repeat, :integer, public?: true, allow_nil?: false
    attribute :price, :float, public?: true, allow_nil?: false
    attribute :fixed_discount, :float, public?: true, allow_nil?: false
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :service, Service do
      public? true
    end

    has_many :subscriptions, Subscription do
      public? true
    end
  end

  calculations do
    calculate :undeletable_calc, :boolean, expr(subscriptions |> count() > 0), public?: true
    calculate :fixed_discount_percent_calc, :float, expr(fixed_discount / 100), public?: true
    calculate :discounted_price_calc, :float, expr(fixed_discount / 100 * price), public?: true
  end
end
