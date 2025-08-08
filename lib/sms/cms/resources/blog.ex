defmodule CMSApp.Resources.Blog do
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
    table "cms_blogs"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :slug,
               :compartment,
               :category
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:cms_blog_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :cms_blog

    queries do
      list :list_cms_blogs, :list
      read_one :read_one_cms_blog, :public_read
      get :edit_cms_blog, :edit
    end

    mutations do
      create :create_related_upsert_cms_blog, :create_related_upsert
    end
  end

  code_interface do
    define :read
    define :edit, args: [:id]
    define :by_id, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :public_read do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
    end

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
      prepare build(
                load: [
                  thumbnails: [:cdn],
                  attachments: [:cdn]
                ]
              )

      get? true
      get_by :id
    end

    read :by_id do
      get? true

      prepare build(
                load: [
                  :category_localized,
                  :author_name,
                  :author_picture,
                  :duration_localized,
                  :inserted_at_localized,
                  thumbnails: [:cdn],
                  attachments: [:cdn]
                ]
              )

      get_by :id
    end

    create :create_related do
      argument :thumbnails, {:array, :map}
      argument :attachments, {:array, :map}
      change manage_relationship(:thumbnails, type: :direct_control)
      change manage_relationship(:attachments, type: :direct_control)
    end

    update :update_related do
      argument :thumbnails, {:array, :map}
      argument :attachments, {:array, :map}
      change manage_relationship(:thumbnails, type: :direct_control)
      change manage_relationship(:attachments, type: :direct_control)
    end

    create :create_related_upsert do
      upsert? true
      argument :thumbnails, {:array, :map}
      argument :attachments, {:array, :map}
      change manage_relationship(:thumbnails, type: :direct_control)
      change manage_relationship(:attachments, type: :direct_control)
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
    uuid_primary_key :id, public?: true, writable?: true

    attribute :title, :string do
      allow_nil? false
      public? true
    end

    attribute :category, __MODULE__.Dsl.Attributes.BlogCategory do
      allow_nil? false
      public? true
    end

    attribute :compartment, __MODULE__.Dsl.Attributes.BlogCompartment do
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

  relationships do
    has_many :thumbnails, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "blog_thumbnail_attachments"}},
      destination_attribute: :resource_id,
      sort: [id: :asc],
      public?: true

    has_one :thumbnail, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "blog_thumbnail_attachments"}},
      destination_attribute: :resource_id,
      public?: true,
      sort: [id: :asc],
      from_many?: true

    has_many :attachments, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "blog_attachment_attachments"}},
      destination_attribute: :resource_id,
      sort: [id: :asc],
      public?: true

    has_one :paper_trail_version, CMSApp.Resources.Blog.Version do
      destination_attribute :version_source_id
      source_attribute :id
      from_many? true
      sort version_at: :asc
      public? true
    end

    has_one :i18n_category, SmsApp.Resources.LocalizedType do
      source_attribute :category
      destination_attribute :value
      filter namespace: :blog_category_type
      public? true
    end

    has_one :i18n_compartment, SmsApp.Resources.LocalizedType do
      source_attribute :compartment
      destination_attribute :value
      filter namespace: :blog_compartment_type
      public? true
    end
  end

  calculations do
    calculate :author_name,
              :string,
              expr(paper_trail_version.user.full_name) do
      public? true
    end

    calculate :author_picture, :string, expr(paper_trail_version.user.picture) do
      public? true
    end

    calculate :author_email_or_phone, :string, expr(paper_trail_version.user.email_or_phone) do
      public? true
    end
  end

  calculations do
    calculate :category_localized, :string do
      calculation expr(i18n_category.name_localized)
      public? true
    end

    calculate :compartment_localized, :string do
      calculation expr(i18n_compartment.name_localized)
      public? true
    end

    calculate :duration_localized, :string do
      calculation expr(inserted_at)
      public? true
    end

    calculate :inserted_at_localized, :string do
      calculation expr(inserted_at)
      public? true
    end
  end
end
