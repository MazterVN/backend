defmodule ServiceApp.Resources.PaymentInfo do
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
    table "invoice_payment_infos"
    repo Sms.Repo

    references do
      reference :file, on_update: :update, on_delete: :nilify
    end
  end

  graphql do
    type :invoice_payment_infos

    queries do
      list :list_invoice_payment_infos, :list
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
    uuid_primary_key :id, writable?: true, type: :string
    timestamps(public?: true)
  end

  relationships do
    belongs_to :file, MediaApp.Resources.File do
      public? true
    end
  end
end
