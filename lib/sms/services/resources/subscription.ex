defmodule ServiceApp.Resources.Subscription do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "subscriptions"
    repo Sms.Repo

    references do
      reference :student_service, on_update: :update
      reference :service_fee, on_update: :update
    end
  end

  graphql do
    type :subscriptions

    queries do
      list :list_subscriptions, :list
    end
  end

  code_interface do
    define :create
    define :update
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
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :overdue_amount, :float, public?: true, allow_nil?: false
    attribute :overdue_day, :integer, public?: true, allow_nil?: false
    attribute :starts_at, :date, public?: true, allow_nil?: false
    attribute :expires_at, :date, public?: true, allow_nil?: false
    attribute :cancel_at_expires, :boolean, public?: true, allow_nil?: false
    attribute :price, :float, public?: true, allow_nil?: false
    attribute :fixed_discount, :float, public?: true, allow_nil?: false
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      public? true
    end

    belongs_to :service_fee, ServiceApp.Resources.ServiceFee do
      public? true
    end

    has_many :payments, ServiceApp.Resources.Payment

    many_to_many :discounts, DiscountApp.Resources.Discount do
      through DiscountApp.Resources.StudentServiceDiscount
      source_attribute :student_service_id
      source_attribute_on_join_resource :student_service_id
      destination_attribute :id
      destination_attribute_on_join_resource :discount_id
      sort starts_at: :desc

      filter expr(
               parent(starts_at) >= starts_at and
                 datetime_add(parent(expires_at), -1, :day) <= expires_at and unit == :percent
             )
    end
  end

  calculations do
    calculate :fixed_discount_percent, :float, expr(fixed_discount / 100), public?: true

    calculate :discounted_price, :float, expr(price - fixed_discount / 100 * price), public?: true

    calculate :total_discount, :float, expr(price - discounted_price), public?: true
    calculate :additional_discount, :float, expr(0), public?: true
    calculate :paid_amount, :float, expr(0), public?: true
    calculate :due_amount, :float, expr(0), public?: true
    calculate :amount_to_pay, :float, expr(0), public?: true
    calculate :paid_date, :datetime, expr(nil), public?: true
    calculate :payment_id, :string, expr(""), public?: true
    calculate :duration_ago, :string, expr(""), public?: true

    calculate :month_repeat, :integer, expr(0), public?: true

    calculate :starts_at_format_calc, :date, expr(starts_at), public?: true
    calculate :expires_at_format_calc, :date, expr(expires_at), public?: true

    calculate :day_interval_calc,
              :integer,
              expr(0),
              public?: true
  end
end
