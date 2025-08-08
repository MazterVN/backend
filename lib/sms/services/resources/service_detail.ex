defmodule ServiceApp.Resources.ServiceDetail do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  require Ash.Sort

  postgres do
    table "service_details"
    repo Sms.Repo

    references do
      reference :service, on_update: :update
      reference :service_name, on_update: :update
    end
  end

  graphql do
    type :service_details

    queries do
      list :list_service_details, :list
      list :export_bio_check_list_data, :export_bio_check_list_data
      action :export_bio_check_list, :export_bio_check_list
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

    # %{items: this}
    read :export_bio_check_list_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :student_service_ids, {:array, :uuid}, allow_nil?: false
      filter expr(student_services.study_year_id == ^arg(:study_year_id))
      filter expr(id in ^arg(:service_detail_ids))
    end

    action :export_bio_check_list, :string do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :student_service_ids, {:array, :uuid}, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportBioCheckList
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :service, ServiceApp.Resources.Service do
      public? true
    end

    belongs_to :service_name, ServiceApp.Resources.ServiceName do
      read_action :read_by_language
      allow_nil? false
      public? true
    end

    has_many :service_names, ServiceApp.Resources.ServiceName do
      source_attribute :service_name_id
      destination_attribute :service_name_id
      public? true
    end

    has_many :service_name_ens, ServiceApp.Resources.ServiceName do
      source_attribute :service_name_id
      destination_attribute :service_name_id
      filter language: :en
      public? true
    end

    has_many :service_name_kms, ServiceApp.Resources.ServiceName do
      source_attribute :service_name_id
      destination_attribute :service_name_id
      filter language: :km
      public? true
    end

    has_many :subject_grouping_service_details,
             GradeScoreApp.Resources.SubjectGroupingServiceDetail do
      public? true
    end

    has_one :subject_grouping_service_detail,
            GradeScoreApp.Resources.SubjectGroupingServiceDetail do
      source_attribute :id
      destination_attribute :service_detail_id
      public? true
    end

    has_one :service_name_localized, ServiceApp.Resources.ServiceName do
      source_attribute :service_name_id
      destination_attribute :service_name_id
      filter expr(language == ^context(:language))
      public? true
    end

    has_one :study_year, GradeApp.Resources.StudyYear do
      no_attributes? true
      filter expr(id == ^context(:study_year_id))
      filter expr(is_nil(study_year_id))
      from_many? true
      public? true
    end

    has_many :student_services, ServiceApp.Resources.StudentService do
      source_attribute :id
      destination_attribute :service_detail_id
      filter expr(study_year_id == ^context(:study_year_id))

      filter expr(
               is_nil(length(type(^context(:student_service_ids), {:array, :uuid}))) or
                 id in ^context(:student_service_ids)
             )

      filter expr(
               is_nil(type(^context(:is_active), :boolean)) or is_active == ^context(:is_active)
             )

      sort [{Ash.Sort.expr_sort(student.name), :asc}]
      public? true
    end

    has_many :subject_grouping_details, GradeScoreApp.Resources.SubjectGroupingDetail do
      no_attributes? true

      filter expr(subject_grouping_service_detail.service_detail_id == parent(id))

      filter expr(
               is_nil(type(^context(:subject_grouping_detail_ids), {:array, :uuid})) or
                 is_nil(length(type(^context(:subject_grouping_detail_ids), {:array, :uuid}))) or
                 id in ^context(:subject_grouping_detail_ids)
             )

      sort sort_order: :asc
      public? true
    end
  end

  calculations do
    calculate :service_name_calc, :string, expr(service_name_localized.name), public?: true
    calculate :service_name_en_calc, :string, expr(service_name_ens.name), public?: true
    calculate :service_name_km_calc, :string, expr(service_name_kms.name), public?: true
    calculate :begins_at_calc, :date, expr(service.begins_at), public?: true
    calculate :ends_at_calc, :date, expr(service.ends_at), public?: true
    calculate :print_at, :utc_datetime, expr(fragment("now()")), public?: true

    calculate :service_name_km, :string, expr(service_name.name_km), public?: true
    calculate :service_name_en, :string, expr(service_name.name_en), public?: true
  end

  aggregates do
    count :student_service_count, :student_services, public?: true

    count :student_service_female_count, :student_services do
      filter expr(student.gender == :female)
      public? true
    end

    count :student_service_passed_gpa_count, :student_services do
      filter expr(
               new_gpa >=
                 subject_grouping.gpa_condition.passed_gpa
             )

      public? true
    end

    count :student_service_passed_gpa_female_count, :student_services do
      filter expr(
               new_gpa >=
                 subject_grouping.gpa_condition.passed_gpa and
                 student.gender == :female
             )

      public? true
    end

    count :student_service_failed_gpa_count, :student_services do
      filter expr(
               new_gpa <
                 subject_grouping.gpa_condition.passed_gpa
             )

      public? true
    end

    count :student_service_failed_gpa_female_count, :student_services do
      filter expr(
               new_gpa <
                 subject_grouping.gpa_condition.passed_gpa and
                 student.gender == :female
             )

      public? true
    end

    count :student_service_drop_out_count, :student_services do
      filter expr(new_gpa == 0)
      public? true
    end

    count :student_service_drop_out_female_count, :student_services do
      filter expr(new_gpa == 0 and student.gender == :female)
      public? true
    end
  end
end
