defmodule AccountApp.Resources.MenuPermission do
  use Ash.Resource,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "menu_permissions"
    repo Sms.Repo
  end

  identities do
    identity :unique, [:menu_id, :permission_id]
  end

  graphql do
    type :menu_permissions

    queries do
      list :list_menu_permissions, :list
    end
  end

  code_interface do
    define :create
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
    belongs_to :menu, AccountApp.Resources.Menu,
      allow_nil?: false,
      attribute_writable?: true,
      public?: true

    belongs_to :permission, AccountApp.Resources.Permission,
      allow_nil?: false,
      attribute_writable?: true,
      public?: true
  end

  calculations do
    calculate :role_permission_id, :uuid, expr(""), public?: true
    calculate :is_granted, :boolean, expr(false), public?: true
  end
end
