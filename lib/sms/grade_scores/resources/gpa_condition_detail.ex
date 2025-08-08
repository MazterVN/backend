defmodule GradeScoreApp.Resources.GpaConditionDetail do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "gpa_condition_details"
    repo Sms.Repo

    references do
      reference :grade_level, on_update: :update
      reference :gpa_condition, on_update: :update
    end
  end

  identities do
    identity :unique,
             [
               :gpa_condition_id,
               :start_cond_op,
               :start_cond_value,
               :end_cond_op,
               :end_cond_value,
               :grade_level_id,
               :deleted_at
             ]
  end

  graphql do
    type :gpa_condition_details
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :end_cond_op, :string do
      allow_nil? false
      public? true
    end

    attribute :end_cond_value, :float do
      allow_nil? false
      constraints min: 0, max: 200
      public? true
    end

    attribute :start_cond_op, :string do
      allow_nil? false
      public? true
    end

    attribute :start_cond_value, :float do
      allow_nil? false
      constraints min: 0, max: 200
      public? true
    end

    attribute :deleted_at, :integer, default: 0, public?: true
    create_timestamp :inserted_at
    update_timestamp :updated_at
  end

  relationships do
    belongs_to :gpa_condition, GradeScoreApp.Resources.GpaCondition do
      public? true
    end

    belongs_to :grade_level, GradeApp.Resources.GradeLevel do
      allow_nil? false
      public? true
    end

    has_many :grade_level_ens, GradeApp.Resources.GradeLevel do
      source_attribute :grade_level_id
      destination_attribute :grade_level_id
      filter language: :en
      public? true
    end

    has_many :grade_level_kms, GradeApp.Resources.GradeLevel do
      source_attribute :grade_level_id
      destination_attribute :grade_level_id
      filter language: :km
      public? true
    end
  end

  calculations do
    calculate :grade_level_name, :string, expr(grade_level.name_localized), public?: true
    calculate :grade_level_name_km, :string, expr(grade_level.name_km), public?: true
    calculate :grade_level_name_en, :string, expr(grade_level.name_en), public?: true
  end
end
