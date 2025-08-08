defmodule AccountApp.Resources.Permission do
  use Ash.Resource,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias AshGraphql.Types

  postgres do
    table "permissions"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:resource, :action], where: expr(is_nil(archived_at))
  end

  archive do
    exclude_destroy_actions([:hard_destroy])
  end

  graphql do
    type :permissions

    queries do
      list :list_permissions, :list
    end

    mutations do
      action :generate_permissions, :generate
    end
  end

  code_interface do
    define :read
    define :create
    define :update
    define :get, args: [:id]
    define :edit, args: [:id]
    define :list_by_resource, args: [:resource]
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
        default_limit 100
      end
    end

    destroy :hard_destroy do
      soft? false
    end

    read :list_by_resource do
      argument :resource, __MODULE__.Dsl.Attributes.Resource
      filter expr(resource == ^arg(:resource))
    end

    read :get do
      get? true
      get_by :id
    end

    read :edit do
      get? true
      get_by :id
    end

    action :generate, :boolean do
      run &__MODULE__.Dsl.Actions.Generate.run(&1, &2)
    end
  end

  policies do
    policy action_type(:read) do
      authorize_if always()
    end

    policy action_type(:create) do
      authorize_if Sms.RoleAccess
    end

    policy action_type(:action) do
      authorize_if Sms.RoleAccess
    end

    policy action_type(:update) do
      authorize_if Sms.RoleAccess
    end

    policy action_type(:destroy) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :resource, __MODULE__.Dsl.Attributes.Resource do
      allow_nil? false
      description "resource's name like `study_year`"
      public? true
    end

    attribute :action, :string do
      allow_nil? false
      description "action's like `create`, `read`, `update`, `destroy`"
      public? true
    end

    attribute :action_group, Types.ActionGroup,
      allow_nil?: false,
      description: "action's group `read | write`",
      public?: true

    attribute :description, :string do
      constraints trim?: true, allow_empty?: false, min_length: 3, max_length: 1000
      description "description of the permission"
      public? true
    end

    attribute :doc_page, :string do
      constraints trim?: true, allow_empty?: false, min_length: 3, max_length: 500
      description "link to the documentation page"
      public? true
    end

    timestamps(public?: true)
  end

  calculations do
    calculate :role_permission_id, :uuid, expr(""), public?: true
    calculate :is_granted, :boolean, expr(false), public?: true

    calculate :full_permission, :string do
      calculation expr(resource <> ":" <> action)
      description "permission's name like `study-year:create`"
      public? true
    end
  end
end
