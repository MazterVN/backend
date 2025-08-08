defmodule GradeScoreApp.Resources.GradeScore do
  alias Sms.Util
  require Ash.Query

  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    notifiers: [Ash.Notifier.PubSub],
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshPaperTrail.Resource,
      AshGraphql.Resource
    ]

  postgres do
    table "grade_scores"
    repo Sms.Repo

    references do
      reference :months_of_year, on_update: :update
      reference :subject_grouping_detail, on_update: :update
      reference :student_service, on_update: :update
    end
  end

  identities do
    identity :unique, [:student_service_id, :subject_grouping_detail_id, :months_of_year_id]
  end

  graphql do
    type :grade_scores

    mutations do
      update :batch_update_grade_score, action: :batch_update
    end
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      public?: true,
      domain: AccountApp.Api,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:grade_scores_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  code_interface do
    define :create_upsert
    define :create
    define :update
    define :get, args: [:id]
    define :batch_update, action: :batch_update
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :get do
      get_by :id
    end

    update :batch_update do
      accept []
      argument :grade_scores, {:array, :map}, allow_nil?: false

      change manage_relationship(
               :grade_scores,
               Util.AshManageRelationship.opts(:update_and_create)
             )
    end

    create :create_upsert do
      upsert? true
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  pub_sub do
    module SmsWeb.Endpoint
    prefix "grade_scores"
    publish :create, ["create_upsert", :subject_grouping_detail_id, :months_of_year_id]
    publish :update, ["create_upsert", :subject_grouping_detail_id, :months_of_year_id]
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :score, :float, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :months_of_year, GradeApp.Resources.MonthsOfYear do
      allow_nil? false
      attribute_writable? true
      public? true
    end

    # TODO: 4
    belongs_to :student_service, ServiceApp.Resources.StudentService do
      allow_nil? false
      # filter expr(subject_grouping.id == parent(subject_grouping_detail.subject_grouping_id))
      public? true
    end

    belongs_to :subject_grouping_detail, GradeScoreApp.Resources.SubjectGroupingDetail do
      allow_nil? false
      public? true
    end

    has_many :grade_scores, __MODULE__ do
      no_attributes? true
      public? true
    end

    has_one :grade_score_template_detail, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      source_attribute :months_of_year_id
      destination_attribute :months_of_year_id
      public? true
      allow_nil? false
    end
  end

  calculations do
    calculate :gpa,
              :float,
              expr(score * subject_grouping_detail.subject_grouping.gpa / max_score),
              public?: true

    calculate :sort_order, :integer, expr(subject_grouping_detail.sort_order), public?: true
    calculate :max_score, :float, expr(subject_grouping_detail.max_score), public?: true

    calculate :full_subject_calc, :string, expr(subject_grouping_detail.full_subject_calc),
      public?: true

    calculate :full_subject_en_calc, :string, expr(subject_grouping_detail.full_subject_en_calc),
      public?: true

    calculate :full_subject_km_calc, :string, expr(subject_grouping_detail.full_subject_km_calc),
      public?: true

    calculate :grade_level, :string, expr("N/A"), public?: true
    calculate :grade_level_km, :string, expr("N/A"), public?: true
    calculate :grade_level_en, :string, expr("N/A"), public?: true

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
