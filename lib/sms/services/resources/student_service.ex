defmodule ServiceApp.Resources.StudentService do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshOban,
      AshGraphql.Resource,
      AshPaperTrail.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Sort
  alias Sms.Util
  alias ServiceApp.Resources.ServiceType
  alias AshGraphql.Types
  alias Sms.Resources.Dsl.Arguments.Datamanager

  postgres do
    table "student_services"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"

    references do
      reference :student, on_update: :update
      reference :study_year, on_update: :update
      reference :service_detail, on_update: :update
      reference :service_type, on_update: :update
    end
  end

  oban do
    triggers do
      trigger :export_student_profile_job do
        action :export_student_profile_job
        queue :default
        max_attempts 10
        scheduler_cron false

        worker_module_name ServiceApp.Resources.StudentService.AshOban.Worker.ExportStudentProfileJob

        scheduler_module_name ServiceApp.Resources.StudentService.AshOban.Scheduler.ExportStudentProfileJob
      end
    end
  end

  identities do
    identity :unique, [:student_id, :study_year_id, :service_detail_id],
      where: expr(is_nil(archived_at))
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:student_service_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :student_services

    queries do
      list :list_student_services, :list
      list :list_student_service_with_attendance, :list_with_attendance
      get :edit_student_service, :edit
      action :student_service_export_student_profile, :export_student_profile
      list :list_student_service_with_score, :list_with_score
      list :export_new_student_list_data, :export_new_student_list_data
      action :export_new_student_list, :export_new_student_list
      list :export_student_profile_data, :export_student_profile_data
      list :list_student_note_report, :list_student_note_report
      get :get_student_note_report, :get_student_note_report
      action :student_service_fill_enrollment_draft, :fill_enrollment_draft
    end

    mutations do
      create :create_upsert_student_service, :create_upsert
      action :batch_upgrade_student_service, :batch_upgrade
    end
  end

  code_interface do
    define :attendance_detail_action, args: [:id]
    define :student_note_detail_action, args: [:id]
    define :edit, args: [:id]
    define :create
    define :clone_related, args: [:clone_grade_scores]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :read_by_ids do
      argument :ids, {:array, :uuid}, allow_nil?: false
      filter expr(id in ^arg(:ids))
    end

    action :fill_enrollment_draft,
           Util.to_ash_type(:enrollment_draft,
             fields: [
               students: [
                 type: {:array, Util.to_ash_type(StudentApp.Resources.EnrollmentStudentDraft)}
               ],
               addresses: [
                 type: {:array, Util.to_ash_type(StudentApp.Resources.EnrollmentAddressDraft)}
               ],
               parents: [
                 type: {:array, Util.to_ash_type(StudentApp.Resources.EnrollmentParentDraft)}
               ]
             ]
           ) do
      argument :student_service_id, :uuid, allow_nil?: false
      run &__MODULE__.Dsl.Actions.FillEnrollmentDraft.run(&1, &2)
    end

    action :batch_upgrade, :boolean do
      argument :student_service_ids, {:array, :uuid}, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      argument :service_type_id, :uuid, allow_nil?: false
      argument :shift_type, Types.ShiftType, allow_nil?: false
      argument :note, :string, allow_nil?: false
      run &__MODULE__.Dsl.Actions.BatchUpgrade.run(&1, &2)
    end

    read :attendance_detail_action do
      get? true
      get_by :id
    end

    read :student_note_detail_action do
      get? true
      get_by :id
    end

    read :list_with_attendance do
      argument :filter_date, :date, allow_nil?: false
      argument :timetable_id, :uuid, allow_nil?: false
      filter expr(timetables.id == ^arg(:timetable_id))
      prepare build(sort: [{Ash.Sort.expr_sort(student.name), :asc}])
      prepare __MODULE__.Dsl.Actions.ListWithAttendance.Preparations.EnsureDailyAttendanceExists

      pagination do
        offset? true
        countable true
        default_limit 250
        max_page_size 250
      end
    end

    read :list_with_score do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :subject_grouping_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(service_detail_id in ^arg(:service_detail_ids))
      prepare build(sort: [{Ash.Sort.expr_sort(student.name), :asc}])
      prepare __MODULE__.Dsl.Actions.Preparations.PrepareScore

      pagination do
        offset? true
        countable true
        default_limit 250
        max_page_size 250
      end
    end

    read :list do
      argument :datamanager, Datamanager.Type
      argument :start_date, :date
      argument :end_date, :date
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 500
        max_page_size 500
      end
    end

    read :list_student_note_report do
      argument :datamanager, Datamanager.Type
      argument :start_date, :date
      argument :end_date, :date
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 250
        max_page_size 250
      end
    end

    read :get_student_note_report do
      argument :start_date, :date
      argument :end_date, :date
      get? true
      get_by :id
    end

    read :edit do
      get? true
      get_by :id
    end

    read :read_by_id do
      get? true
      get_by :id
    end

    create :clone_related do
      argument :clone_grade_scores, {:array, :map} do
        allow_nil? false
      end

      argument :student_attendances, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:clone_grade_scores, type: :direct_control)
      change manage_relationship(:student_attendances, type: :direct_control)
    end

    create :create_upsert do
      upsert? true
    end

    # %{items: this}
    read :export_new_student_list_data do
      argument :student_service_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false

      filter expr(
               is_nil(length(type(^arg(:student_service_ids), {:array, :uuid}))) or
                 id in type(^arg(:student_service_ids), {:array, :uuid})
             )

      filter expr(
               is_nil(length(type(^arg(:service_detail_ids), {:array, :uuid}))) or
                 service_detail_id in type(^arg(:service_detail_ids), {:array, :uuid})
             )
    end

    action :export_new_student_list, :string do
      argument :student_service_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      run __MODULE__.Dsl.Actions.ExportNewStudentList
    end

    action :export_student_profile, :boolean do
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :student_service_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      run __MODULE__.Dsl.Actions.ExportStudentProfile
    end

    read :export_student_profile_data do
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :student_service_ids, {:array, :uuid}, default: [], allow_nil?: false

      filter expr(
               is_nil(length(type(^arg(:student_service_ids), {:array, :uuid}))) or
                 id in type(^arg(:student_service_ids), {:array, :uuid})
             )

      filter expr(
               is_nil(length(type(^arg(:service_detail_ids), {:array, :uuid}))) or
                 service_detail_id in type(^arg(:service_detail_ids), {:array, :uuid})
             )
    end

    action :export_student_profile_job, :boolean do
      argument :context, :map, default: %{}
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :student_service_ids, {:array, :uuid}, default: [], allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportStudentProfileJob
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :is_active, :boolean, public?: true
    attribute :note, :string, public?: true
    attribute :shift_type, Types.ShiftType, allow_nil?: false, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_one :i18n_shift_type, SmsApp.Resources.LocalizedType do
      source_attribute :shift_type
      destination_attribute :value
      filter namespace: :shift_type
      public? true
    end

    has_many :logs, ServiceApp.Resources.StudentServiceLog, public?: true

    has_one :latest_register, ServiceApp.Resources.StudentServiceLog do
      from_many? true
      filter expr(type == :register)
      sort date: :desc
      public? true
    end

    has_one :latest_drop, ServiceApp.Resources.StudentServiceLog do
      from_many? true
      filter expr(type == :drop)
      sort date: :desc
      public? true
    end

    has_many :student_note_student_services, StudentApp.Resources.StudentNoteStudentService do
      public? true
    end

    many_to_many :student_notes, StudentApp.Resources.StudentNote do
      through StudentApp.Resources.StudentNoteStudentService

      filter expr(
               is_nil(type(^context(:start_date), :date)) or
                 is_nil(type(^context(:end_date), :date)) or
                 fragment(
                   "DATE(?) BETWEEN ? AND ?",
                   note_at,
                   ^context(:start_date),
                   ^context(:end_date)
                 )
             )

      public? true
    end

    has_many :attachments, MediaApp.Resources.Attachment do
      no_attributes? true
      # Prevent to use relationship_context will cause migration generation error
      read_action :for_student_note
      filter expr(student_note_student_service.student_service_id == parent(id))

      filter expr(
               is_nil(type(^context(:start_date), :date)) or
                 is_nil(type(^context(:end_date), :date)) or
                 fragment(
                   "DATE(?) BETWEEN ? AND ?",
                   student_note_student_service.student_note.note_at,
                   ^context(:start_date),
                   ^context(:end_date)
                 )
             )

      sort id: :asc
      public? true
    end

    belongs_to :student, StudentApp.Resources.Student, allow_nil?: false, public?: true

    has_one :student_parent, StudentApp.Resources.StudentParent do
      source_attribute :student_id
      destination_attribute :student_id
      public? true
    end

    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    has_one :study_year_localized, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter expr(language == ^context(:language))
      public? true
    end

    has_many :study_year_ens, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter language: :en
      public? true
    end

    has_many :study_year_kms, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      filter language: :km
      public? true
    end

    has_many :study_years, GradeApp.Resources.StudyYear do
      source_attribute :study_year_id
      destination_attribute :study_year_id
      sort sort_order: :desc
      public? true
    end

    belongs_to :service_detail, ServiceApp.Resources.ServiceDetail do
      allow_nil? false
      public? true
    end

    has_one :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      no_attributes? true
      filter expr(subject_grouping_service_detail.service_detail_id == parent(service_detail_id))
      public? true
    end

    has_one :service_name, ServiceApp.Resources.ServiceName do
      no_attributes? true
      filter expr(service_detail.id == parent(service_detail_id))
      public? true
    end

    has_many :timetables, TimetableApp.Resources.Timetable do
      source_attribute :service_detail_id
      destination_attribute :service_detail_id
      public? true
    end

    has_many :student_attendances, AttendanceApp.Resources.StudentAttendance do
      source_attribute :id
      destination_attribute :student_service_id
      public? true
    end

    has_many :student_attendance_reports, AttendanceApp.Resources.StudentAttendance do
      source_attribute :id
      destination_attribute :student_service_id

      filter expr(
               if(
                 is_nil(type(^context(:start_date), :date)) or
                   is_nil(type(^context(:end_date), :date)),
                 do: true,
                 else:
                   fragment(
                     "DATE(?) BETWEEN ? AND ?",
                     datetime,
                     type(^context(:start_date), :date),
                     type(^context(:end_date), :date)
                   )
               )
             )

      public? true
    end

    has_one :student_attendance, AttendanceApp.Resources.StudentAttendance do
      source_attribute :id
      destination_attribute :student_service_id
      public? true
    end

    has_one :attendance, AttendanceApp.Resources.StudentAttendance do
      source_attribute :id
      destination_attribute :student_service_id
      filter expr(fragment("DATE(?)", datetime) == type(^context(:filter_date), :date))
      filter expr(timetable_id == ^context(:timetable_id))
      public? true
    end

    belongs_to :service_type, ServiceApp.Resources.ServiceType do
      read_action :read_by_language
      allow_nil? false
      public? true
    end

    has_one :service_type_localized, ServiceApp.Resources.ServiceType do
      source_attribute :service_type_id
      destination_attribute :service_type_id
      filter expr(language == ^context(:language))
      public? true
    end

    has_many :service_types, ServiceType do
      source_attribute :service_type_id
      destination_attribute :id
      public? true
    end

    # TODO: 3
    has_many :scores, GradeScoreApp.Resources.GradeScore do
      source_attribute :id
      destination_attribute :student_service_id

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 subject_grouping_detail_id in ^context(:subject_grouping_detail_ids)
             )

      filter expr(
               is_nil(type(^context(:months_of_year_id), :uuid)) or
                 months_of_year_id == ^context(:months_of_year_id)
             )

      filter expr(
               is_nil(type(^context(:subject_grouping_id), :uuid)) or
                 subject_grouping_detail.subject_grouping_id == ^context(:subject_grouping_id)
             )

      public? true
      sort [{Ash.Sort.expr_sort(subject_grouping_detail.sort_order), :asc}]
    end

    has_many :subject_grouping_details, GradeScoreApp.Resources.SubjectGroupingDetail do
      no_attributes? true
      sort sort_order: :asc
      public? true
    end

    has_one :subject_grouping_service_detail,
            GradeScoreApp.Resources.SubjectGroupingServiceDetail do
      source_attribute :service_detail_id
      destination_attribute :service_detail_id
      filter expr(study_year_id == parent(study_year_id))
      public? true
    end

    has_many :clone_grade_scores, GradeScoreApp.Resources.GradeScore do
      source_attribute :id
      destination_attribute :student_service_id
    end

    has_one :transfer_from, ServiceApp.Resources.StudentServiceTransfer do
      source_attribute :id
      destination_attribute :from_id
      public? true
    end

    has_one :transfer, ServiceApp.Resources.StudentServiceTransfer do
      no_attributes? true
      filter expr(parent(id) == from_id or parent(id) == to_id)
      public? true
    end

    has_one :transfer_to, ServiceApp.Resources.StudentServiceTransfer do
      source_attribute :id
      destination_attribute :to_id
      public? true
    end

    has_many :score_monthly_details, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      no_attributes? true
      sort sort_order: :asc
      filter expr(grade_score_template_id == ^context(:grade_score_template_id))
      filter expr(type == :monthly)
      public? true
    end

    has_many :score_semester_details, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      no_attributes? true
      sort sort_order: :asc
      filter expr(grade_score_template_id == ^context(:grade_score_template_id))
      filter expr(type == :semester)
      public? true
    end

    has_many :score_month_templates, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      no_attributes? true
      sort sort_order: :asc
      filter expr(grade_score_template_id == ^context(:grade_score_template_id))
      public? true
    end

    has_many :student_service_score_template_details,
             ServiceApp.Resources.StudentServiceScoreTemplateDetail do
      filter expr(
               grade_score_template_detail.grade_score_template_id ==
                 ^context(:grade_score_template_id)
             )

      sort [{Ash.Sort.expr_sort(grade_score_template_detail.sort_order), :asc}]

      public? true
    end

    has_many :monthly_student_service_score_template_details,
             ServiceApp.Resources.StudentServiceScoreTemplateDetail do
      filter expr(
               grade_score_template_detail.grade_score_template_id ==
                 ^context(:grade_score_template_id)
             )

      filter expr(grade_score_template_detail.type == :monthly)
      sort [{Ash.Sort.expr_sort(grade_score_template_detail.sort_order), :asc}]
      public? true
    end

    # TODO: 1
    has_many :grade_score_template_details, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      no_attributes? true
      filter expr(grade_score_template_id == ^context(:grade_score_template_id))
      filter expr(parent(id) == student_service.id)
      public? true
    end

    has_many :semester_student_service_score_template_details,
             ServiceApp.Resources.StudentServiceScoreTemplateDetail do
      filter expr(
               is_nil(type(^context(:grade_score_template_id), :uuid)) or
                 grade_score_template_detail.grade_score_template_id ==
                   ^context(:grade_score_template_id)
             )

      filter expr(grade_score_template_detail.type == :semester)
      sort [{Ash.Sort.expr_sort(grade_score_template_detail.sort_order), :asc}]
      public? true
    end

    has_many :semester_grade_scores,
             GradeScoreApp.Resources.SemesterGradeScore do
      filter expr(
               is_nil(type(^context(:subject_grouping_id), :uuid)) or
                 subject_grouping_detail.subject_grouping_id == ^context(:subject_grouping_id)
             )

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 subject_grouping_detail_id in ^context(:subject_grouping_detail_ids)
             )

      sort sort_order: :asc
      public? true
    end
  end

  calculations do
    calculate :annual_avg_gpa,
              :float,
              expr((semester_gpa + monthly_avg_gpa) / 2),
              public?: true

    calculate :annual_rank,
              :integer,
              expr(fragment("RANK() OVER (ORDER BY ? DESC)", annual_avg_gpa)),
              public?: true

    calculate :monthly_avg_gpa,
              :float,
              expr(avg(monthly_student_service_score_template_details, field: :gpa)),
              public?: true

    calculate :monthly_rank,
              :integer,
              expr(fragment("RANK() OVER (ORDER BY ? DESC)", monthly_avg_gpa)),
              public?: true

    calculate :total_semester_score,
              :float,
              expr(
                fragment(
                  "COALESCE(?, 0)",
                  sum(semester_student_service_score_template_details, field: :total_score) /
                    count(semester_student_service_score_template_details)
                )
              ),
              public?: true

    calculate :semester_gpa,
              :float,
              expr(total_semester_score / new_total_max_score * new_sg_gpa),
              public?: true

    calculate :semester_rank,
              :integer,
              expr(fragment("RANK() OVER (ORDER BY ? DESC)", semester_gpa)),
              public?: true

    calculate :allow_edit,
              :boolean,
              expr(note_count == 0 and attendance_count == 0 and grade_score_count == 0) do
      public? true
    end

    calculate :with_student_calc,
              :string,
              expr(student.name_calc <> " / " <> service_detail.service_name_localized.name),
              public?: true

    calculate :service_name_calc,
              :string,
              expr(service_detail.service_name.name_localized),
              public?: true

    calculate :transfer_calc,
              :string,
              expr(
                if not is_nil(transfer.from_id),
                  do:
                    transfer.from.service_detail.service_name.name_localized <>
                      " -> " <> transfer.to.service_detail.service_name.name_localized,
                  else: nil
              ),
              public?: true

    calculate :transfer_from_calc,
              :string,
              expr(transfer_from.to.service_detail.service_name.name_localized),
              public?: true

    calculate :transfer_to_calc,
              :string,
              expr(transfer_to.from.service_detail.service_name.name_localized),
              public?: true

    calculate :total_max_score,
              :float,
              expr(subject_grouping.total_max_score),
              public?: true

    calculate :new_total_max_score,
              :float,
              expr(subject_grouping.new_total_max_score),
              public?: true

    calculate :sg_gpa, :float, expr(subject_grouping.gpa), public?: true

    calculate :new_sg_gpa,
              :float,
              expr(subject_grouping.gpa),
              public?: true

    calculate :gpa, :float, expr(total_score / total_max_score * sg_gpa), public?: true

    calculate :new_total_score,
              :float,
              expr(fragment("COALESCE(?, 0)", sum(scores, field: :score))),
              public?: true

    calculate :new_gpa,
              :float,
              expr(
                new_total_score / new_total_max_score *
                  subject_grouping.gpa
              ),
              public?: true

    calculate :grade_level, :string, expr("N/A"), public?: true
    calculate :grade_level_km, :string, expr("N/A"), public?: true
    calculate :grade_level_en, :string, expr("N/A"), public?: true
    calculate :rank, :integer, expr(0), public?: true

    calculate :new_rank,
              :integer,
              expr(fragment("RANK() OVER (ORDER BY ? DESC)", new_gpa)),
              public?: true

    calculate :student_name, :string, expr(student.name), public?: true

    calculate :service_name_localized, :string, expr(service_name.name_localized), public?: true

    calculate :study_year_name, :string, expr(study_year.value), public?: true

    calculate :attendance_late,
              :string,
              expr(
                attendance_present_late <>
                  " time(s) " <> attendance_present_late_time <> " minute(s)"
              ),
              public?: true

    calculate :student_name_calc,
              :string,
              expr(
                student.name <>
                  "::" <>
                  student.latin <>
                  "::" <> student.gender <> "::" <> service_name <> "::" <> student.tel
              ),
              public?: true

    calculate :service_name_en, :string, expr(service_detail.service_name_ens.name), public?: true

    calculate :service_name_km, :string, expr(service_detail.service_name_kms.name), public?: true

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
                      subject_grouping.gpa_condition_id,
                      new_gpa,
                      new_gpa
                    )
                  )

      public? true
    end

    calculate :annual_grade_level_id, :uuid do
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
                      subject_grouping.gpa_condition_id,
                      annual_avg_gpa,
                      annual_avg_gpa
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

    calculate :annual_grade_level_name, :string do
      argument :language, AshGraphql.Types.Language, allow_nil?: true

      calculation expr(
                    fragment(
                      "SELECT name FROM grade_levels WHERE grade_level_id = ? AND lower(language) = lower(?) LIMIT 1",
                      annual_grade_level_id,
                      if(is_nil(^arg(:language)),
                        do: ^context(:language),
                        else: ^arg(:language)
                      )
                    )
                  )

      public? true
    end

    calculate :annual_grade_level_name_km,
              :string,
              expr(annual_grade_level_name(language: :km)),
              public?: true

    calculate :annual_grade_level_name_en,
              :string,
              expr(annual_grade_level_name(language: :en)),
              public?: true

    calculate :grade_level_name_km, :string, expr(grade_level_name(language: :km)), public?: true
    calculate :grade_level_name_en, :string, expr(grade_level_name(language: :en)), public?: true

    calculate :student_note_performance_improvement_letter,
              :integer,
              expr(
                count(attachments,
                  field: :type,
                  query: [
                    filter: expr(type == :performance_improvement_letter)
                  ]
                )
              ),
              public?: true

    calculate :student_note_warning_letter,
              :integer,
              expr(
                count(attachments,
                  field: :type,
                  query: [filter: expr(type == :warning_letter)]
                )
              ),
              public?: true

    calculate :student_note_contract,
              :integer,
              expr(
                count(attachments,
                  field: :type,
                  query: [filter: expr(type == :contract)]
                )
              ),
              public?: true

    calculate :student_note_other,
              :integer,
              expr(
                count(attachments,
                  field: :type,
                  query: [filter: expr(type == :other)]
                )
              ),
              public?: true

    calculate :localized_shift_type, :string do
      calculation expr(i18n_shift_type.name_localized)
      public? true
    end
  end

  aggregates do
    count :note_count, [:student_note_student_services] do
      public? true
    end

    count :attendance_count, [:student_attendance_reports] do
      public? true
    end

    count :grade_score_count, [:scores] do
      public? true
    end

    sum :total_score, :scores, :score, public?: true

    count :attendance_absent, [:student_attendance_reports] do
      filter expr(type == :absent)
      default 0
      public? true
    end

    count :attendance_absent_excused, [:student_attendance_reports] do
      filter expr(type == :absent_excused)
      public? true
    end

    count :attendance_present_late, [:student_attendance_reports] do
      filter expr(type == :present_late)
      public? true
    end

    sum :attendance_present_late_time, [:student_attendance_reports], :late_time do
      filter expr(type == :present_late)
      public? true
    end

    count :attendance_present, [:student_attendance_reports] do
      filter expr(type == :present)
      public? true
    end
  end
end
