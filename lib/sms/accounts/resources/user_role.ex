defmodule AccountApp.Resources.UserRole do
  use Ash.Resource,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "user_roles"
    repo Sms.Repo

    references do
      reference :user, on_delete: :delete, on_update: :update
    end
  end

  identities do
    identity :unique_user_role, [:user_id, :role_id]
  end

  graphql do
    type :user_roles
  end

  code_interface do
    define :create
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]
  end

  policies do
    policy action_type(:read) do
      authorize_if always()
    end

    policy action(:create) do
      authorize_if always()
    end

    policy action_type([:update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :is_default, :boolean do
      public? true
      default false
      allow_nil? false
      description "default role for the user"
    end
  end

  relationships do
    belongs_to :user, AccountApp.Resources.User do
      allow_nil? false
      attribute_type :string

      public? true
    end

    belongs_to :role, AccountApp.Resources.Role do
      allow_nil? false

      public? true
    end
  end
end
