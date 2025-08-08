defmodule GradeScoreApp.Resources.GpaCondition do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "gpa_conditions"
    repo Sms.Repo
  end

  graphql do
    type :gpa_conditions

    queries do
      list :list_gpa_conditions, :list
      list :list_best_practice, :list
      get :edit_gpa_condition, :edit
      get :edit_best_practice, :edit
    end

    mutations do
      create :create_related_gpa_condition, :create_related
      update :update_related_gpa_condition, :update_related
      create :create_related_best_practice, :create_related_best_practice
      update :update_related_best_practice, :update_related_best_practice
    end
  end

  code_interface do
    define :edit, args: [:id]
    define :update
  end

  actions do
    default_accept :*

    defaults [:read, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    create :create_related do
      argument :gpa_condition_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:gpa_condition_details, type: :direct_control)
    end

    update :update_related do
      argument :gpa_condition_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:gpa_condition_details, type: :direct_control)
    end

    create :create_related_best_practice do
      argument :best_practices, {:array, :map}, allow_nil?: false
      change manage_relationship(:best_practices, type: :direct_control)
    end

    update :update_related_best_practice do
      argument :best_practices, {:array, :map}, allow_nil?: false
      change manage_relationship(:best_practices, type: :direct_control)
    end

    update :update do
      argument :gpa_condition_details, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:gpa_condition_details, type: :direct_control)
    end

    create :create do
      argument :gpa_condition_details, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:gpa_condition_details, type: :direct_control)
    end

    read :edit do
      prepare build(load: [:gpa_condition_details])
      get? true
      get_by :id
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :description, :string, allow_nil?: false, public?: true
    attribute :name, :string, allow_nil?: false, public?: true

    attribute :passed_gpa, :float,
      allow_nil?: false,
      constraints: [min: 0, max: 100],
      public?: true

    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :gpa_condition_details, GradeScoreApp.Resources.GpaConditionDetail, public?: true
    has_many :best_practices, GradeScoreApp.Resources.GpaConditionDetail, public?: true
  end
end
