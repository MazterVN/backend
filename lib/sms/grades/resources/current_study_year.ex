defmodule GradeApp.Resources.CurrentStudyYear do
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
    table "current_study_years"
    repo Sms.Repo

    references do
      reference :study_year, on_update: :update
    end
  end

  graphql do
    type :current_study_years

    queries do
      list :list_current_study_years, :list
      read_one :read_one_current_study_year, :read_one
    end

    mutations do
      create :create_upsert_current_study_year, :create_upsert
    end
  end

  code_interface do
    define :read
  end

  actions do
    default_accept :*

    defaults [:read, :update, :create, :destroy]

    read :read_one do
      prepare build(limit: 1, sort: [inserted_at: :desc])
      get? true
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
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
    belongs_to :study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end
  end
end
