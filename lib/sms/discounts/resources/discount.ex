defmodule DiscountApp.Resources.Discount do
  use Ash.Resource,
    domain: DiscountApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  postgres do
    table "discounts"
    repo Sms.Repo
  end

  graphql do
    type :discounts

    queries do
      list :list_discounts, :list
      get :edit_discount, :edit
    end

    mutations do
      create :create_related_upsert_discount, :create_related_upsert
    end
  end

  code_interface do
    define :create_related
    define :update_related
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

    create :create_related do
      argument :student_service_discounts, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:student_service_discounts, type: :direct_control)
    end

    update :update_related do
      argument :student_service_discounts, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:student_service_discounts, type: :direct_control)
    end

    read :get do
      prepare build(load: [student_service_discounts: :student_service])
      get? true
      get_by :id
    end

    read :edit do
      prepare build(load: [student_service_discounts: :student_service])
      get? true
      get_by :id
    end

    create :create_related_upsert do
      upsert? true

      argument :student_service_discounts, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:student_service_discounts, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :value, :float, public?: true
    attribute :unit, AshGraphql.Types.DiscountUnit, default: :percent, public?: true
    attribute :starts_at, :datetime, public?: true
    attribute :expires_at, :datetime, public?: true
    attribute :description, :string, public?: true
    attribute :limit_usage, :integer, default: 0, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end

  relationships do
    has_many :student_service_discounts, DiscountApp.Resources.StudentServiceDiscount do
      destination_attribute :discount_id
      public? true
    end

    # many_to_many :student_services, ServiceApp.Resources.StudentService do
    #   through(DiscountApp.Resources.StudentServiceDiscount)
    #   source_attribute_on_join_resource(:discount_id)
    #   destination_attribute_on_join_resource(:student_service_id)
    # end
  end

  calculations do
    calculate :value_calc, :string, expr((value * 100) <> "%"), public?: true

    calculate :limit_usage_calc,
              :string,
              expr(if limit_usage == 0, do: "Unlimited", else: limit_usage <> " times"),
              public?: true
  end
end
