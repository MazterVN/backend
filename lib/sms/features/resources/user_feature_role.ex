defmodule FeatureApp.Resources.UserFeatureRole do
  use Ash.Resource,
    domain: FeatureApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "user_feature_roles"
    repo Sms.Repo

    references do
      reference :user, on_update: :update, on_delete: :delete
      reference :feature_role, on_update: :update
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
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
    attribute :deleted_at, :integer, default: 0, public?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end

  relationships do
    belongs_to :user, AccountApp.Resources.User do
      public? true
      attribute_type :string
    end

    belongs_to :feature_role, FeatureApp.Resources.FeatureRole do
      public? true
    end
  end
end
