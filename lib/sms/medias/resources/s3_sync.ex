defmodule MediaApp.Resources.S3Sync do
  use Ash.Resource,
    domain: MediaApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "s3_syncs"
    repo Sms.Repo

    references do
      reference :s3_sync, on_delete: :delete, on_update: :update
    end
  end

  identities do
    identity :unique, [:uri]
  end

  graphql do
    queries do
      list :list_s3_sync, :list
    end

    type :s3_syncs
  end

  code_interface do
    define :create
    define :update
    define :destroy
    define :create_upsert

    define :get
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]

    read :get do
      get? true
      get_by :uri
    end

    create :create_upsert do
      upsert_identity :unique
      upsert? true
    end

    read :list do
      prepare Helper.Datamanager
      prepare build(sort: [inserted_at: :desc])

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
    attribute :bucket, :string, allow_nil?: false, public?: true
    attribute :uri, :string, allow_nil?: false, public?: true
    attribute :size, :float, allow_nil?: false, public?: true
    attribute :e_tag, :string, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :s3_sync, __MODULE__ do
      source_attribute :parent_uri
      destination_attribute :uri
      attribute_type :string
      public? true
    end

    has_many :s3_syncs, __MODULE__ do
      source_attribute :uri
      destination_attribute :parent_uri
      public? true
    end
  end
end
