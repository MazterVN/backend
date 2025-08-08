defmodule MediaApp.Resources.Folder do
  use Ash.Resource,
    domain: MediaApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "folders"
    repo Sms.Repo

    references do
      reference :user, on_update: :update, on_delete: :delete
    end
  end

  graphql do
    type :folders

    queries do
      list :list_folder, :read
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
    uuid_primary_key :id, writable?: true, type: :string
    attribute :name, :string, public?: true
    attribute :folder_id, :string, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :user, AccountApp.Resources.User,
      public?: true,
      allow_nil?: false,
      attribute_type: :string
  end
end
