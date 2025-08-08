defmodule BlogApp.Resources.Post do
  use Ash.Resource,
    domain: BlogApp.Api,
    data_layer: AshPostgres.DataLayer,
    notifiers: [Ash.Notifier.PubSub],
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "posts"
    repo Sms.Repo
  end

  graphql do
    type :posts

    queries do
      list :list_posts, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read, :update, :destroy]

    create :create do
      argument :user_id, :string, allow_nil?: false
      change manage_relationship(:user_id, :user, type: :append_and_remove)
    end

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

  pub_sub do
    module SmsWeb.Endpoint
    prefix "posts"
    publish :create, "created"
    publish :destroy, "destroyed"
  end

  attributes do
    uuid_primary_key :id, public?: true

    attribute :title, :string do
      public? true
      constraints trim?: true, allow_empty?: false
    end

    attribute :content, :string do
      public? true
      constraints trim?: true, allow_empty?: false
    end

    timestamps(public?: true)
  end

  relationships do
    has_many :comments, BlogApp.Resources.Comment

    belongs_to :user, AccountApp.Resources.User do
      public? true
      attribute_type :string
    end
  end
end
