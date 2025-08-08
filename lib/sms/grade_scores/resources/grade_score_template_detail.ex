defmodule GradeScoreApp.Resources.GradeScoreTemplateDetail do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "grade_score_template_details"
    repo Sms.Repo

    references do
      reference :months_of_year, on_update: :update
      reference :grade_score_template, on_update: :update
    end
  end

  graphql do
    type :grade_score_template_details

    queries do
      list :list_grade_score_template_details, :list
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
    attribute :type, Types.ExamType, allow_nil?: false, public?: true
    attribute :sort_order, :integer, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :grade_score_template, GradeScoreApp.Resources.GradeScoreTemplate do
      public? true
    end

    belongs_to :months_of_year, GradeApp.Resources.MonthsOfYear do
      allow_nil? false
      read_action :read_by_language
      public? true
    end

    has_one :student_service_score_template_detail,
            ServiceApp.Resources.StudentServiceScoreTemplateDetail do
      source_attribute :id
      destination_attribute :grade_score_template_detail_id
      public? true
    end

    has_one :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      no_attributes? true
      filter expr(grade_score_template.id == parent(grade_score_template_id))
      public? true
    end

    has_one :student_service, ServiceApp.Resources.StudentService do
      no_attributes? true
      # filter expr(id == "daac6556-9ae8-4d62-ba9f-9768a0995716")
      # from_many? true
      public? true
    end
  end

  calculations do
    calculate :months_of_year_name, :string, expr(months_of_year.name_localized), public?: true
    calculate :months_of_year_name_km, :string, expr(months_of_year.name_km), public?: true
    calculate :months_of_year_name_en, :string, expr(months_of_year.name_en), public?: true
  end
end
