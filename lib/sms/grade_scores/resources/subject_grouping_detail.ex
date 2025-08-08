defmodule GradeScoreApp.Resources.SubjectGroupingDetail do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  postgres do
    table "subject_grouping_details"
    repo Sms.Repo

    references do
      reference :score_type, on_update: :update
      reference :subject_grouping, on_update: :update
    end
  end

  graphql do
    type :subject_grouping_details

    queries do
      list :list_subject_grouping_details, :list
    end
  end

  actions do
    default_accept :*

    defaults [:create, :read, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [sort_order: :asc])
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
    attribute :sort_order, :integer, public?: true

    attribute :max_score, :float,
      allow_nil?: false,
      constraints: [min: 0, max: 200],
      public?: true

    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      allow_nil? false
      public? true
    end

    belongs_to :subject, GradeApp.Resources.Subject do
      allow_nil? false
      read_action :read_by_language
      public? true
    end

    has_many :subjects, GradeApp.Resources.Subject do
      source_attribute :subject_id
      destination_attribute :id
      public? true
    end

    has_many :subject_kms, GradeApp.Resources.Subject do
      source_attribute :subject_id
      destination_attribute :id
      filter language: :km
      public? true
    end

    has_many :subject_ens, GradeApp.Resources.Subject do
      source_attribute :subject_id
      destination_attribute :id
      filter language: :en
      public? true
    end

    belongs_to :score_type, GradeApp.Resources.ScoreType do
      allow_nil? false
      read_action :read_by_language
      public? true
    end

    has_many :score_types, GradeApp.Resources.ScoreType do
      source_attribute :score_type_id
      destination_attribute :score_type_id
      public? true
    end

    has_one :grade_score, GradeScoreApp.Resources.GradeScore, public?: true

    has_one :subject_grouping_service_detail,
            GradeScoreApp.Resources.SubjectGroupingServiceDetail do
      source_attribute :subject_grouping_id
      destination_attribute :subject_grouping_id
    end
  end

  calculations do
    calculate :full_subject_calc,
              :string,
              expr(subject.value),
              public?: true

    calculate :full_subject_en_calc,
              :string,
              expr(subject_ens.name),
              public?: true

    calculate :full_subject_km_calc,
              :string,
              expr(subject_kms.name),
              public?: true

    calculate :subject_name_localized,
              :string,
              expr(subject.name_localized),
              public?: true

    calculate :subject_name_km, :string, expr(subject.name_km), public?: true
    calculate :subject_name_en, :string, expr(subject.name_en), public?: true
  end
end
