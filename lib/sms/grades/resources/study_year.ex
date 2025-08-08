defmodule GradeApp.Resources.StudyYear do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query
  require Ash.Sort
  alias AshGraphql.Types

  postgres do
    table "study_years"
    repo Sms.Repo
  end

  identities do
    # When not is_nill(study_year_id) -> true | false
    identity :unique, [:language, :name, :study_year_id]
  end

  graphql do
    type :study_years

    queries do
      list :list_study_years, :list
      list :read_study_years, :general_read
      get :edit_study_year, :edit
      read_one :export_certificate_of_education_data, :export_certificate_of_education_data
      read_one :score_monthly_certificate_data, :score_monthly_certificate_data
      read_one :score_monthly_transcript_data, :score_monthly_transcript_data
      read_one :score_monthly_ranking_table_data, :score_monthly_ranking_table_data
      read_one :score_monthly_check_list_data, :score_monthly_check_list_data
      read_one :score_monthly_check_list_template_data, :score_monthly_check_list_template_data
      read_one :score_monthly_honor_list_data, :score_monthly_honor_list_data
      read_one :export_new_student_info_data, :export_new_student_info_data

      read_one :export_student_card_six_six_by_nine_seven_mm_data,
               :export_student_card_six_six_by_nine_seven_mm_data

      read_one :export_student_card_five_four_by_eighty_five_mm_data,
               :export_student_card_five_four_by_eighty_five_mm_data

      action :export_student_card_six_six_by_nine_seven_mm,
             :export_student_card_six_six_by_nine_seven_mm

      action :export_student_card_five_four_by_eighty_five_mm,
             :export_student_card_five_four_by_eighty_five_mm

      action :export_new_student_info, :export_new_student_info
      action :export_certificate_of_education, :export_certificate_of_education
    end

    mutations do
      create :create_related_study_year, :create_related
      update :update_related_study_year, :update_related
    end
  end

  code_interface do
    define :read
    define :create_related
    define :create, action: :create
    define :update, action: :update
    define :update_related
    define :edit, args: [:id]
    define :get, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :update, :create, :destroy]

    read :general_read do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      prepare build(sort: [language: :desc])
    end

    read :read_by_language do
      argument :language, Types.Language
      prepare Helper.Datamanager
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      filter expr(is_nil(study_year_id))
      prepare Helper.Datamanager
      prepare build(sort: [sort_order: :asc])

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      prepare build(load: [:study_years])
      filter expr(is_nil(study_year_id))
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:study_years])
      get? true
      get_by :id
    end

    update :update_related do
      argument :study_years, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:study_years, type: :direct_control)
    end

    create :create_related do
      argument :study_years, {:array, :map} do
        allow_nil? false
      end

      change manage_relationship(:study_years, type: :direct_control)
    end

    read :export_certificate_of_education_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :student_service_ids, {:array, :uuid}, allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
    end

    action :export_certificate_of_education, :string do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :student_service_ids, {:array, :uuid}, allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportCertificateOfEducation
    end

    read :score_monthly_certificate_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
    end

    # TODO: 1
    read :score_monthly_transcript_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
    end

    read :score_monthly_ranking_table_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      argument :is_active, :boolean, default: true
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
    end

    read :score_monthly_check_list_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
      prepare ServiceApp.Resources.StudentService.Dsl.Actions.Preparations.PrepareScore
    end

    read :score_monthly_check_list_template_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      argument :with_preparation, :boolean, default: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
      prepare ServiceApp.Resources.StudentService.Dsl.Actions.Preparations.PrepareScore
    end

    read :score_monthly_honor_list_data do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :study_year_id, :uuid, allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, allow_nil?: false
      argument :months_of_year_id, :uuid, allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
      filter expr(is_nil(study_year_id))
    end

    read :export_student_card_six_six_by_nine_seven_mm_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
    end

    read :export_student_card_five_four_by_eighty_five_mm_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
    end

    read :export_new_student_info_data do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      filter expr(id == ^arg(:study_year_id))
    end

    action :export_new_student_info, :string do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportNewStudentInfo
    end

    action :export_student_card_six_six_by_nine_seven_mm, :string do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportStudentCardSixSixByNineSevenMm
    end

    action :export_student_card_five_four_by_eighty_five_mm, :string do
      argument :study_year_id, :uuid, allow_nil?: false
      argument :student_ids, {:array, :uuid}, default: [], allow_nil?: false
      argument :is_active, :boolean, default: true
      argument :service_detail_ids, {:array, :uuid}, default: [], allow_nil?: false
      run __MODULE__.Dsl.Actions.ExportStudentCardFiveFourByEightyFiveMm
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :language, Types.Language, allow_nil?: false, public?: true
    attribute :begins_at, :date, public?: true, allow_nil?: false, default: &Date.utc_today/0
    attribute :ends_at, :date, public?: true, allow_nil?: false, default: &Date.utc_today/0
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :sort_order, :integer, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :study_year, __MODULE__ do
      public? true
    end

    has_one :localized, __MODULE__ do
      filter expr(language == ^context(:language))
      public? true
    end

    has_one :in_km, __MODULE__ do
      filter expr(language == :km)
      public? true
    end

    has_one :in_en, __MODULE__ do
      filter expr(language == :en)
      public? true
    end

    has_many :localized_types, __MODULE__ do
      public? true
    end

    has_one :i18n_language, SmsApp.Resources.LocalizedType do
      source_attribute :language
      destination_attribute :value
      filter namespace: :language_type
      public? true
    end

    has_one :km, __MODULE__ do
      filter expr(language == :km)
      public? true
    end

    has_one :en, __MODULE__ do
      filter expr(language == :en)
      public? true
    end

    has_many :study_years, __MODULE__ do
      sort language: :desc
      public? true
    end

    has_many :services, ServiceApp.Resources.Service do
      sort inserted_at: :desc
      public? true
    end

    has_many :service_details, ServiceApp.Resources.ServiceDetail do
      no_attributes? true
      filter expr(id in ^context(:service_detail_ids))
      public? true
    end

    has_one :months_of_year, GradeApp.Resources.MonthsOfYear do
      no_attributes? true
      filter expr(id == ^context(:months_of_year_id))
      filter expr(is_nil(months_of_year_id))
      from_many? true
      public? true
    end

    # TODO: 2
    has_many :student_services, ServiceApp.Resources.StudentService do
      filter expr(
               not (is_nil(length(type(^context(:service_detail_ids), {:array, :uuid}))) and
                      is_nil(length(type(^context(:student_service_ids), {:array, :uuid}))))
             )

      filter expr(
               is_nil(length(type(^context(:student_service_ids), {:array, :uuid}))) or
                 id in type(^context(:student_service_ids), {:array, :uuid})
             )

      filter expr(
               is_nil(length(type(^context(:service_detail_ids), {:array, :uuid}))) or
                 service_detail_id in type(^context(:service_detail_ids), {:array, :uuid})
             )

      filter expr(
               is_nil(type(^context(:is_active), :boolean)) or is_active == ^context(:is_active)
             )

      sort [{Ash.Sort.expr_sort(student.name), :asc}]
      public? true
    end

    has_many :students, StudentApp.Resources.Student do
      no_attributes? true

      filter expr(
               is_nil(length(type(^context(:student_ids), {:array, :uuid}))) or
                 id in type(^context(:student_ids), {:array, :uuid})
             )

      filter expr(
               is_nil(length(type(^context(:service_detail_ids), {:array, :uuid}))) or
                 student_services.service_detail_id in type(
                   ^context(:service_detail_ids),
                   {:array, :uuid}
                 )
             )

      sort name: :asc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
    calculate :print_at, :utc_datetime, expr(fragment("now()")), public?: true
  end

  aggregates do
    count :total, :study_years, public?: true
    count :student_service_count, :student_services, public?: true

    count :student_service_female_count, :student_services do
      filter expr(student.gender == :female)
      public? true
    end
  end
end
