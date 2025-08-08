defmodule GradeScoreApp.Resources.SemesterGradeScore do
  require Ash.Query

  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "semester_grade_scores"
    repo Sms.Repo
  end

  identities do
    identity :unique, [:student_service_id, :subject_grouping_detail_id]
  end

  graphql do
    type :semester_grade_scores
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
    attribute :score, :float, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end

    belongs_to :subject_grouping_detail, GradeScoreApp.Resources.SubjectGroupingDetail do
      allow_nil? false
      public? true
    end
  end

  calculations do
    calculate :gpa,
              :float,
              expr(score * subject_grouping_detail.subject_grouping.gpa / max_score),
              public?: true

    calculate :sort_order, :integer, expr(subject_grouping_detail.sort_order), public?: true
    calculate :max_score, :float, expr(subject_grouping_detail.max_score), public?: true

    calculate :rank,
              :integer,
              expr(
                fragment(
                  "RANK() OVER (PARTITION BY ? ORDER BY ? DESC)",
                  subject_grouping_detail_id,
                  gpa
                )
              ),
              public?: true

    calculate :grade_level_id, :uuid do
      calculation expr(
                    fragment(
                      """
                        SELECT grade_level_id
                        FROM gpa_condition_details
                        WHERE gpa_condition_id = ?
                          AND eval_op(?, start_cond_op, start_cond_value)
                          AND eval_op(?, end_cond_op, end_cond_value)
                        LIMIT 1
                      """,
                      subject_grouping_detail.subject_grouping.gpa_condition_id,
                      gpa,
                      gpa
                    )
                  )

      public? true
    end

    calculate :grade_level_name, :string do
      argument :language, AshGraphql.Types.Language, allow_nil?: true

      calculation expr(
                    fragment(
                      "SELECT name FROM grade_levels WHERE grade_level_id = ? AND lower(language) = lower(?) LIMIT 1",
                      grade_level_id,
                      if(is_nil(^arg(:language)),
                        do: ^context(:language),
                        else: ^arg(:language)
                      )
                    )
                  )

      public? true
    end

    calculate :grade_level_name_km, :string, expr(grade_level_name(language: :km)), public?: true
    calculate :grade_level_name_en, :string, expr(grade_level_name(language: :en)), public?: true
  end
end
