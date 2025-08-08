defmodule ServiceApp.Resources.StudentServiceScoreTemplateDetail do
  require Ash.Sort

  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_service_score_template_details"
    repo Sms.Repo
  end

  identities do
    identity :unique, [:student_service_id, :grade_score_template_detail_id]
  end

  graphql do
    type :student_service_score_template_details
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
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      public? true
      allow_nil? false
    end

    belongs_to :grade_score_template_detail, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      public? true
      allow_nil? false
    end

    has_one :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      no_attributes? true

      filter expr(
               grade_score_template.grade_score_template_detail.id ==
                 parent(grade_score_template_detail_id)
             )

      public? true
    end

    has_many :scores, GradeScoreApp.Resources.GradeScore do
      source_attribute :student_service_id
      destination_attribute :student_service_id

      filter expr(
               months_of_year.grade_score_template_detail.id ==
                 parent(grade_score_template_detail_id)
             )

      filter expr(
               is_nil(type(^context(:subject_grouping_id), :uuid)) or
                 subject_grouping_detail.subject_grouping_id == ^context(:subject_grouping_id)
             )

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 subject_grouping_detail_id in ^context(:subject_grouping_detail_ids)
             )

      public? true
      sort [{Ash.Sort.expr_sort(subject_grouping_detail.sort_order), :asc}]
    end
  end

  calculations do
    calculate :total_max_score,
              :float,
              expr(subject_grouping.new_total_max_score),
              public?: true

    calculate :sg_gpa,
              :float,
              expr(subject_grouping.gpa),
              public?: true

    # Fomular(
    #   total_score / total_max_score *
    #     subject_grouping.gpa
    # ),
    calculate :gpa,
              :float,
              expr(
                fragment("COALESCE(?, 0)", sum(scores, field: :score)) /
                  subject_grouping.new_total_max_score *
                  subject_grouping.gpa
              ),
              public?: true

    calculate :total_score, :float do
      calculation expr(fragment("COALESCE(?, 0)", sum(scores, field: :score)))
      public? true
    end
  end
end
