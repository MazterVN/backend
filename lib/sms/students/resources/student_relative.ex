defmodule StudentApp.Resources.StudentRelative do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_relatives"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :student_id,
               :relative_id,
               :related_student_id
             ],
             where: expr(is_nil(archived_at))
  end

  graphql do
    type :student_relative

    queries do
      list :list_student_relatives, :list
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
    uuid_primary_key :id, public?: true, writable?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student, StudentApp.Resources.Student do
      allow_nil? false

      public? true
    end

    belongs_to :related_student, StudentApp.Resources.Student do
      allow_nil? false
      source_attribute :related_student_id
      destination_attribute :id

      public? true
    end

    belongs_to :relative, GradeApp.Resources.Relative do
      allow_nil? false
      read_action :read_by_language
      public? true
    end
  end
end
