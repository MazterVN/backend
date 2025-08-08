defmodule StudentApp.Resources.EnrollmentSettingSource do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "enrollment_setting_sources"
    repo Sms.Repo

    references do
      reference :subject_grouping, on_update: :update
      reference :service_detail, on_update: :update
      reference :study_year, on_update: :update
    end
  end

  graphql do
    type :enrollment_setting_sources

    queries do
      list :list_enrollment_setting_sources, :list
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
    timestamps(public?: true)
  end

  relationships do
    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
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

    belongs_to :service_detail, ServiceApp.Resources.ServiceDetail do
      allow_nil? false
      public? true
    end

    has_one :student_service, ServiceApp.Resources.StudentService do
      source_attribute :service_detail_id
      destination_attribute :service_detail_id
      allow_nil? false
      public? true
    end
  end
end
