defmodule DiscountApp.Resources.StudentServiceDiscount do
  use Ash.Resource,
    domain: DiscountApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  postgres do
    table "student_service_discounts"
    repo Sms.Repo

    references do
      reference :discount, on_update: :update
      reference :student_service, on_update: :update
    end
  end

  graphql do
    type :student_service_discounts

    queries do
      list :list_student_service_discounts, :list
    end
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
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      public? true
      allow_nil? false
    end

    belongs_to :discount, DiscountApp.Resources.Discount do
      public? true
      allow_nil? false
    end
  end
end
