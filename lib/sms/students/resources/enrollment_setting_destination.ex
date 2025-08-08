defmodule StudentApp.Resources.EnrollmentSettingDestination do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Resource.Preparation.Builtins

  postgres do
    table "enrollment_setting_destinations"
    repo Sms.Repo

    references do
      reference :subject_grouping, on_update: :update
      reference :service_detail, on_update: :update
      reference :study_year, on_update: :update
    end
  end

  graphql do
    type :enrollment_setting_destinations

    queries do
      list :list_enrollment_setting_destinations, :list
    end
  end

  code_interface do
    define :list_by_enrollment_setting, args: [:enrollment_setting_id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list_by_enrollment_setting do
      argument :enrollment_setting_id, :uuid, allow_nil?: false
      filter expr(enrollment_setting_id == ^arg(:enrollment_setting_id))

      prepare build(
                load: [
                  :academic_discipline_localized,
                  :destination_name,
                  :enrollment_count,
                  :building_room,
                  :service_name_calc
                ]
              )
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
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :max_seat, :integer, allow_nil?: false, constraints: [min: 0], public?: true

    attribute :academic_discipline, __MODULE__.Dsl.Attributes.AcademicDiscipline,
      public?: true,
      default: :other,
      allow_nil?: false

    timestamps(public?: true)
  end

  relationships do
    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    has_one :i18n_academic_discipline, SmsApp.Resources.LocalizedType do
      source_attribute :academic_discipline
      destination_attribute :value
      filter namespace: :academic_discipline_type
      public? true
    end

    belongs_to :enrollment_setting, StudentApp.Resources.EnrollmentSetting do
      allow_nil? false

      public? true
    end

    belongs_to :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      allow_nil? false
      public? true
    end

    belongs_to :building_room, BuildingApp.Resources.BuildingRoom do
      allow_nil? false

      public? true
    end

    belongs_to :service_detail, ServiceApp.Resources.ServiceDetail do
      allow_nil? false
      public? true
    end

    has_one :service_name, ServiceApp.Resources.ServiceName do
      no_attributes? true
      filter expr(service_detail.id == parent(service_detail_id))
      public? true
    end

    has_many :enrollments, StudentApp.Resources.Enrollment, public?: true
  end

  calculations do
    calculate :academic_discipline_name_localized,
              :string,
              expr(i18n_academic_discipline.name_localized),
              public?: true

    calculate :service_name_calc, :string, expr(service_detail.service_name.name_localized),
      public?: true

    calculate :destination_name,
              :string,
              expr(
                service_detail.service_name.name_localized <>
                  " - " <>
                  building_room.full_building_room_name_calc <>
                  " - " <> "(" <> (max_seat - enrollment_count) <> "/" <> max_seat <> ")"
              ),
              public?: true
  end

  aggregates do
    count :enrollment_count, :enrollments, public?: true
  end
end
