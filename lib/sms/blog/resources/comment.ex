defmodule BlogApp.Resources.Comment do
  use Ash.Resource,
    domain: BlogApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias BlogApp.Resources

  postgres do
    table "comments"
    repo Sms.Repo
  end

  graphql do
    type :comments

    queries do
      list :list_comments, :list
    end
  end

  actions do
    default_accept :*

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
    uuid_primary_key :id, public?: true

    attribute :content, :string do
      public? true
      constraints trim?: true, allow_empty?: false
    end

    timestamps(public?: true)
  end

  relationships do
    belongs_to :post, Resources.Post do
      public? true
    end

    belongs_to :user, AccountApp.Resources.User do
      public? true
      attribute_type :string
    end
  end
end
