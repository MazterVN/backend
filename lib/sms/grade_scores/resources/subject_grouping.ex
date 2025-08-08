defmodule GradeScoreApp.Resources.SubjectGrouping do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias GradeScoreApp.Resources.{
    GpaCondition,
    SubjectGroupingServiceDetail,
    SubjectGroupingDetail
  }

  alias GradeApp.Resources.StudyYear

  postgres do
    table "subject_groupings"
    repo Sms.Repo

    references do
      reference :gpa_condition, on_update: :update
    end
  end

  graphql do
    type :subject_groupings

    queries do
      list :list_subject_groupings, :list
      get :edit_subject_grouping, :edit

      action :export_score_monthly_certificate, :export_score_monthly_certificate
      action :export_score_monthly_transcript, :export_score_monthly_transcript
      action :export_score_monthly_ranking_table, :export_score_monthly_ranking_table
      action :export_score_monthly_check_list, :export_score_monthly_check_list
      action :export_score_monthly_check_list_template, :export_score_monthly_check_list_template
      action :export_score_monthly_honor_list, :export_score_monthly_honor_list
    end

    mutations do
      create :create_related_subject_grouping, :create_related
      update :update_related_subject_grouping, :update_related
    end
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:create, :read, :update, :destroy]

    create :create_related do
      argument :subject_grouping_service_details, {:array, :map}, allow_nil?: false
      argument :subject_grouping_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:subject_grouping_service_details, type: :direct_control)
      change manage_relationship(:subject_grouping_details, type: :direct_control)
    end

    update :update_related do
      argument :subject_grouping_service_details, {:array, :map}, allow_nil?: false
      argument :subject_grouping_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:subject_grouping_service_details, type: :direct_control)
      change manage_relationship(:subject_grouping_details, type: :direct_control)
    end

    read :edit do
      prepare build(
                load: [
                  :subject_grouping_details,
                  subject_grouping_service_details: [:service_detail]
                ]
              )

      get? true
      get_by :id
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    action :export_score_monthly_certificate, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :months_of_year_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreMonthlyCertificate
    end

    action :export_score_monthly_transcript, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :months_of_year_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreMonthlyTranscript
    end

    action :export_score_monthly_ranking_table, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :months_of_year_id, :uuid, allow_nil?: false

      argument :format, Sms.Resources.Dsl.Attributes.ReportFormat,
        allow_nil?: false,
        default: :pdf

      run __MODULE__.Dsl.Actions.ExportScoreMonthlyRankingTable
    end

    action :export_score_monthly_check_list, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreMonthlyCheckList
    end

    action :export_score_monthly_check_list_template, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreMonthlyCheckListTemplate
    end

    action :export_score_monthly_honor_list, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreMonthlyHonorList
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :note, :string, allow_nil?: false, public?: true

    attribute :gpa, :float,
      allow_nil?: false,
      allow_nil?: false,
      constraints: [min: 0, max: 200],
      public?: true

    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :study_year, StudyYear do
      allow_nil? false
      read_action :read_by_language

      public? true
    end

    has_many :study_years, StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      read_action :read_by_language
      public? true
    end

    has_many :study_year_ens, StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter language: :en
      public? true
    end

    belongs_to :gpa_condition, GpaCondition do
      allow_nil? false
      public? true
    end

    has_one :grade_score_template, GradeScoreApp.Resources.GradeScoreTemplate do
      allow_nil? false
      public? true
    end

    has_one :grade_score_template_detail, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      no_attributes? true
      filter expr(subject_grouping.id == parent(id))
      public? true
    end

    has_many :subject_grouping_service_details, SubjectGroupingServiceDetail do
      sort sort_order: :asc
      public? true
    end

    # Join helper
    has_one :subject_grouping_service_detail, SubjectGroupingServiceDetail do
      public? true
    end

    has_many :grade_score_templates, GradeScoreApp.Resources.GradeScoreTemplate, public?: true

    has_many :subject_grouping_details, SubjectGroupingDetail do
      sort sort_order: :asc

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 id in ^context(:subject_grouping_detail_ids)
             )

      public? true
    end
  end

  calculations do
    calculate :name_calc, :string, expr(note <> " - " <> gpa), public?: true
  end

  aggregates do
    sum :total_max_score, :subject_grouping_details, :max_score, public?: true
    sum :new_total_max_score, :subject_grouping_details, :max_score, public?: true
  end
end
