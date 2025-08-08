defmodule MediaApp.Resources.File do
  use Ash.Resource,
    domain: MediaApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "files"
    repo Sms.Repo

    references do
      reference :user, on_update: :update, on_delete: :delete
    end
  end

  graphql do
    type :files

    queries do
      list :list_file, :read
    end
  end

  actions do
    default_accept :*

    defaults [:read]
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :name, :string, public?: true
    attribute :size, :float, public?: true
    attribute :type, :string, public?: true
    attribute :path, :string, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :user, AccountApp.Resources.User,
      public?: true,
      allow_nil?: false,
      attribute_type: :string
  end
end
