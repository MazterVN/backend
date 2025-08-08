defmodule AccountApp.Resources.Menu do
  use Ash.Resource,
    primary_read_warning?: false,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias AccountApp.Resources.ActiveMenuPath

  postgres do
    table "menus"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :menu_id,
               :position,
               :gettext_id,
               :path,
               :icon_class,
               :active_paths_key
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:menu_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :menus

    queries do
      list :list_menus, :list
      list :list_root_menus, :list_root
    end

    mutations do
      create :create_related_upsert_menu, :create_related_upsert, hide_inputs: [:id]
    end
  end

  code_interface do
    define :list_root
    define :list_all
  end

  actions do
    default_accept :*

    defaults [:destroy]
    read :list_all

    create :create_sample
    update :update_sample

    read :read do
      primary? true
      prepare __MODULE__.Dsl.Actions.AllRead.Preparations.FilterByActorPermissions
    end

    create :create do
      primary? true
      argument :menus, {:array, :map}
      argument :menu_permissions, {:array, :map}
      change __MODULE__.Dsl.Actions.CreateUpdate.Changes.CreateActivePathsKey
      change manage_relationship(:menus, type: :direct_control)
      change manage_relationship(:menu_permissions, type: :direct_control)
    end

    update :update do
      primary? true
      argument :menus, {:array, :map}
      argument :menu_permissions, {:array, :map}
      change __MODULE__.Dsl.Actions.CreateUpdate.Changes.CreateActivePathsKey
      change manage_relationship(:menus, type: :direct_control)
      change manage_relationship(:menu_permissions, type: :direct_control)
    end

    create :create_related_upsert do
      accept :id
      argument :menus, {:array, __MODULE__.Dsl.Arguments.Menu}
      manual __MODULE__.Dsl.Actions.CreateRelatedUpsert.Manual
    end

    read :list_root do
      prepare __MODULE__.Dsl.Actions.AllRead.Preparations.FilterByActorPermissions
      filter expr(is_nil(menu_id))
      prepare build(sort: [:position])
    end

    read :list do
      prepare __MODULE__.Dsl.Actions.AllRead.Preparations.FilterByActorPermissions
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
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :position, :integer, allow_nil?: false, public?: true
    attribute :gettext_id, :string, allow_nil?: false, public?: true
    attribute :path, :string, allow_nil?: false, public?: true
    attribute :icon_class, :string, allow_nil?: false, public?: true
    attribute :svg, :string, public?: true
    attribute :active_paths, {:array, ActiveMenuPath}, public?: true
    attribute :active_paths_key, :string, allow_nil?: false, public?: true
    attribute :permission_key, :string, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :menu, __MODULE__, public?: true, attribute_writable?: true

    has_many :menus, __MODULE__ do
      source_attribute :id
      destination_attribute :menu_id
      public? true
    end

    has_many :menu_permissions, AccountApp.Resources.MenuPermission, public?: true

    many_to_many :permissions, AccountApp.Resources.Permission do
      through AccountApp.Resources.MenuPermission
      source_attribute_on_join_resource :menu_id
      destination_attribute_on_join_resource :permission_id
      public? true
    end
  end

  calculations do
    calculate :localized_gettext_id, :string do
      calculation __MODULE__.Dsl.Calculations.Index.LocalizedGettextId
      public? true
    end

    calculate :permission_action, :string do
      calculation expr(fragment("REGEXP_REPLACE(?::text, '^menus:', '')", permission_key))
      public? true
    end
  end
end
