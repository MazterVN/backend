defmodule GradeApp.Resources.CurrentEnrollmentStudyYear do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  alias AshGraphql.Types

  postgres do
    table "current_enrollment_study_years"
    repo Sms.Repo
  end

  graphql do
    type :current_enrollment_study_years

    queries do
      list :list_current_enrollment_study_years, :list
      read_one :read_one_current_enrollment_study_year, :read
    end

    mutations do
      create :create_upsert_current_enrollment_study_year, :create_upsert
    end
  end

  code_interface do
    define :read, get?: true
  end

  actions do
    default_accept :*
    defaults [:read, :update, :create, :destroy]

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [:sort_order])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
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

  attributes do
    uuid_primary_key :id, writable?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :source_study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    belongs_to :destination_study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end
  end

  calculations do
    calculate :source_study_year_name, :string, expr(source_study_year.name_localized),
      public?: true

    calculate :destination_study_year_name, :string, expr(destination_study_year.name_localized),
      public?: true
  end
end
