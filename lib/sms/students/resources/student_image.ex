defmodule StudentApp.Resources.StudentImage do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_images"
    repo Sms.Repo

    references do
      reference :student, on_update: :update
      reference :file, on_update: :update, on_delete: :nilify
    end

    custom_indexes do
      index [:inserted_at]
    end
  end

  graphql do
    type :student_images

    queries do
      list :list_student_images, :list
    end
  end

  code_interface do
    define :edit, args: [:id]
    define :to_uri, action: :to_uri
    define :update, action: :update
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

    read :edit do
      get? true
      get_by :id
    end

    action :to_uri, :boolean do
      transaction? true
      run __MODULE__.Dsl.Actions.ToUri
    end
  end

  policies do
    policy action_type([:read]) do
      authorize_if always()
    end

    policy action_type([:action, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :uri, :string, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student, StudentApp.Resources.Student do
      allow_nil? false

      public? true
    end

    belongs_to :file, MediaApp.Resources.File do
      public? true
    end
  end

  aggregates do
    first :profile_path, :file, :path do
      filterable? false
      public? true
    end
  end
end
