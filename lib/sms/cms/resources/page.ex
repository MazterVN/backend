defmodule CMSApp.Resources.Page do
  use Ash.Resource,
    domain: CMSApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "cms_pages"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :slug
             ],
             where: expr(is_nil(archived_at))
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      public?: true,
      domain: AccountApp.Api,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:cms_page_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :cms_page

    queries do
      list :list_cms_pages, :list
      read_one :read_cms_page, :public_read
      get :edit_cms_page, :edit
    end

    mutations do
      create :create_upsert_cms_page, :create_upsert
    end
  end

  code_interface do
    define :read
    define :edit, args: [:id]
    define :by_slug, args: [:slug]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    read :public_read do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
    end

    read :by_slug do
      get? true
      get_by :slug
    end

    create :create_upsert do
      upsert? true
    end
  end

  policies do
    policy action_type([:read]) do
      authorize_if always()
    end

    policy action_type([:create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :title, :string do
      allow_nil? false
      public? true
    end

    attribute :slug, :string do
      allow_nil? false
      public? true
    end

    attribute :markdown, :string do
      public? true
    end

    attribute :html, :string do
      public? true
    end

    timestamps(public?: true)
  end
end
