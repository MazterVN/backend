defmodule ServiceApp.Resources.Invoice do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  postgres do
    table "invoices"
    repo Sms.Repo

    references do
      reference :student, on_update: :update
    end
  end

  graphql do
    type :invoices

    queries do
      list :list_invoices, :list_invoices do
        relay? true
      end
    end
  end

  actions do
    default_accept :*

    defaults [:read]

    read :list_invoices do
      argument :search, :string

      pagination do
        keyset? true
        countable true
        default_limit 50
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
    attribute :invoice_date, :utc_datetime, public?: true
    attribute :paid_at, :utc_datetime, public?: true
    attribute :print_paid_at_count, :integer, public?: true
    attribute :print_nil_paid_at_count, :integer, public?: true
    attribute :is_approved, :boolean, public?: true
    attribute :deleted_at, :integer, public?: true
    timestamps(public?: true, public?: true)
  end

  relationships do
    belongs_to :student, StudentApp.Resources.Student do
      public? true
    end
  end

  calculations do
    calculate :full_name, :boolean, expr(exists(student, name == ^arg(:name))) do
      argument :name, :string, allow_nil?: false
      public? true
    end
  end

  aggregates do
    first :student_name, :student, :name, public?: true
    first :student_latin, :student, :latin, public?: true
  end
end
