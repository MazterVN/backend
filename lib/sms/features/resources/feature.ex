defmodule FeatureApp.Resources.Feature do
  use Ash.Resource,
    domain: FeatureApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "features"
    repo Sms.Repo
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
    attribute :description, :string, public?: true
    attribute :name, :string, public?: true
    attribute :sort_order, :integer, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    create_timestamp :inserted_at, public?: true
    update_timestamp :updated_at, public?: true
  end
end
