defmodule GradeScoreApp.Resources.GradeScoreTemplate do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "grade_score_templates"
    repo Sms.Repo

    references do
      reference :subject_grouping, on_update: :update
    end
  end

  graphql do
    type :grade_score_templates

    queries do
      list :list_grade_score_templates, :list
      get :edit_grade_score_template, :edit
      read_one :score_template_preparation_data, :score_template_preparation_data
      read_one :score_semester_list_data, :score_semester_list_data
      # TODO: 1
      read_one :score_semester_list_data_no_preparation, :score_semester_list_data_no_preparation
      read_one :score_semester_list_summary_data, :score_semester_list_summary_data
      read_one :score_semester_certificate_data, :score_semester_certificate_data
      read_one :score_semester_certificate_formal_data, :score_semester_certificate_formal_data
      read_one :score_semester_transcript_data, :score_semester_transcript_data
      read_one :score_semester_honor_list_data, :score_semester_honor_list_data
      action :export_score_semester_list, :export_score_semester_list
      action :export_score_semester_list_summary, :export_score_semester_list_summary
      action :export_score_semester_certificate, :export_score_semester_certificate
      action :export_score_semester_certificate_formal, :export_score_semester_certificate_formal
      action :export_score_semester_transcript, :export_score_semester_transcript
      action :export_score_semester_honor_list, :export_score_semester_honor_list
    end

    mutations do
      create :create_related_grade_score_template, :create_related
      update :update_related_grade_score_template, :update_related
    end
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:create, :read, :update, :destroy]

    read :edit do
      prepare build(load: [:subject_grouping, :grade_score_template_details])
      get? true
      get_by :id
    end

    create :create_related do
      argument :grade_score_template_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:grade_score_template_details, type: :direct_control)
    end

    update :update_related do
      argument :grade_score_template_details, {:array, :map}, allow_nil?: false
      change manage_relationship(:grade_score_template_details, type: :direct_control)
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

    read :score_semester_list_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    # TODO: 1
    read :score_semester_list_data_no_preparation do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      filter expr(id == ^arg(:grade_score_template_id))
    end

    read :score_semester_list_summary_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    read :score_semester_certificate_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    read :score_semester_certificate_formal_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    read :score_semester_transcript_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    read :score_semester_honor_list_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:grade_score_template_id))
      # Report helper preparation
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareTemplate
      prepare __MODULE__.Dsl.Actions.Preparations.SharedSemesterScorePreparation
    end

    read :score_template_preparation_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :grade_score_template_id, :uuid, allow_nil?: false
      filter expr(id == ^arg(:grade_score_template_id))
    end

    action :export_score_semester_list, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreSemesterList
    end

    action :export_score_semester_list_summary, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false

      argument :format, Sms.Resources.Dsl.Attributes.ReportFormat,
        allow_nil?: false,
        default: :pdf

      run __MODULE__.Dsl.Actions.ExportScoreSemesterListSummary
    end

    action :export_score_semester_certificate, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreSemesterCertificate
    end

    action :export_score_semester_certificate_formal, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreSemesterCertificateFormal
    end

    action :export_score_semester_transcript, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreSemesterTranscript
    end

    action :export_score_semester_honor_list, :string do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :grade_score_template_id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportScoreSemesterHonorList
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :name_en, :string, allow_nil?: false, public?: true
    attribute :note, :string, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      allow_nil? false
      public? true
    end

    has_many :subject_headers, GradeScoreApp.Resources.SubjectGroupingDetail do
      no_attributes? true
      sort sort_order: :asc
      filter expr(subject_grouping_id == parent(subject_grouping_id))

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 id in ^context(:subject_grouping_detail_ids)
             )

      public? true
    end

    has_many :grade_score_template_details, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      sort sort_order: :asc
      public? true
    end

    # Join helper
    has_one :grade_score_template_detail, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      public? true
    end

    has_many :monthly_headers, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      sort sort_order: :asc
      filter expr(type == :monthly)
      public? true
    end

    has_many :student_services, ServiceApp.Resources.StudentService do
      no_attributes? true
      filter expr(service_detail_id == ^context(:service_detail_id))

      filter expr(
               is_nil(type(^context(:is_active), :boolean)) or is_active == ^context(:is_active)
             )

      public? true
    end

    has_one :service_detail, ServiceApp.Resources.ServiceDetail do
      no_attributes? true
      filter expr(id == ^context(:service_detail_id))
      from_many? true
      public? true
    end
  end

  calculations do
    calculate :is_annual, :boolean do
      calculation expr(
                    count(grade_score_template_details, query: [filter: expr(type == :semester)]) >
                      1
                  )

      public? true
    end

    calculate :study_year_name_calc, :string, expr(subject_grouping.study_year.value),
      public?: true

    calculate :study_year_name_km, :string, expr(subject_grouping.study_year.name_km),
      public?: true

    calculate :study_year_name_en, :string, expr(subject_grouping.study_year.name_en),
      public?: true

    calculate :study_year_name_en_calc, :string, expr(subject_grouping.study_year_ens.name),
      public?: true

    calculate :print_at, :utc_datetime, expr(fragment("now()")), public?: true
    calculate :student_service_count, :integer, expr(count(student_services)), public?: true

    calculate :student_service_female_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter: expr(student.gender == :female)
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_passed_gpa_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter:
                          expr(
                            annual_avg_gpa >=
                              subject_grouping.gpa_condition.passed_gpa
                          )
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_passed_gpa_female_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter:
                          expr(
                            annual_avg_gpa >=
                              subject_grouping.gpa_condition.passed_gpa and
                              student.gender == :female
                          )
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_failed_gpa_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter:
                          expr(
                            annual_avg_gpa <
                              subject_grouping.gpa_condition.passed_gpa
                          )
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_failed_gpa_female_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter:
                          expr(
                            annual_avg_gpa <
                              subject_grouping.gpa_condition.passed_gpa and
                              student.gender == :female
                          )
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_drop_out_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter: expr(annual_avg_gpa == 0)
                      ]
                    )
                  )

      public? true
    end

    calculate :student_service_drop_out_female_count,
              :integer do
      calculation expr(
                    count(student_services,
                      query: [
                        filter: expr(annual_avg_gpa == 0 and student.gender == :female)
                      ]
                    )
                  )

      public? true
    end
  end
end
