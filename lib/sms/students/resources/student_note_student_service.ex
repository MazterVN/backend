defmodule StudentApp.Resources.StudentNoteStudentService do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_note_student_services"
    repo Sms.Repo

    references do
      reference :student_service, on_update: :update
    end
  end

  identities do
    identity :unique, [:student_note_id, :student_service_id]
  end

  graphql do
    type :student_note_student_services

    queries do
      list :list_student_note_student_services, :list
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
    belongs_to :student_note, StudentApp.Resources.StudentNote do
      allow_nil? false

      public? true
    end

    belongs_to :student_service, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end
  end
end
