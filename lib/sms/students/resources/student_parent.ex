defmodule StudentApp.Resources.StudentParent do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_parents"
    repo Sms.Repo

    references do
      reference :parent, on_update: :update
    end
  end

  identities do
    identity :unique_id, [:id]
  end

  graphql do
    type :student_parents

    queries do
      list :list_student_parents, :list
      list :list_student_parents_by_student, :list_by_student
    end
  end

  code_interface do
    define :get_by_student_id, args: [:student_id]
    define :edit, args: [:id]
    define :create
    define :update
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

    read :get_by_student_id do
      argument :student_id, :uuid, allow_nil?: false
      filter expr(student_id == ^arg(:student_id))
    end

    read :list_by_student do
      argument :student_id, :uuid, allow_nil?: false
      filter expr(student_id == ^arg(:student_id))
    end

    read :edit do
      get? true
      get_by :id
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
  end

  relationships do
    belongs_to :student, StudentApp.Resources.Student do
      allow_nil? false
      public? true
    end

    belongs_to :parent, ParentApp.Resources.Parent do
      allow_nil? false
      public? true
    end
  end

  calculations do
    calculate :id_calc, :uuid, expr(id), public?: true
  end
end
