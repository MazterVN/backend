defmodule AccountApp.Resources.Role do
  use Ash.Resource,
    domain: AccountApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query
  alias Ash.Query

  postgres do
    table "roles"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:name], where: expr(is_nil(archived_at))
  end

  graphql do
    type :roles

    queries do
      list :list_roles, :list
      get :edit_role, :edit
    end

    mutations do
      create :create_related_upsert_role, :create_related_upsert
    end
  end

  code_interface do
    define :create
    define :update
    define :get, args: [:id]
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    create :create_related_upsert do
      upsert? true
      argument :role_permissions, {:array, :map}
      change manage_relationship(:role_permissions, type: :direct_control)
    end

    create :create do
      primary? true
      argument :role_permissions, {:array, :map}
      change manage_relationship(:role_permissions, type: :direct_control)
    end

    update :update do
      primary? true
      argument :role_permissions, {:array, :map}
      change manage_relationship(:role_permissions, type: :direct_control)
    end

    read :get do
      prepare build(load: [:permissions])
      get? true
      get_by :id
    end

    read :edit do
      prepare build(load: [:permissions, :role_permissions])
      get? true
      get_by :id
    end
  end

  policies do
    policy action_type(:read) do
      authorize_if always()
    end

    policy action_type([:create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :name, :string do
      public? true
      allow_nil? false
      constraints trim?: true, allow_empty?: false, min_length: 3, max_length: 255
    end

    attribute :description, :string do
      public? true
      allow_nil? false
      constraints trim?: true, allow_empty?: false, min_length: 3, max_length: 1000
    end

    timestamps(public?: true)
  end

  relationships do
    has_many :role_permissions, AccountApp.Resources.RolePermission, public?: true

    many_to_many :permissions, AccountApp.Resources.Permission do
      through AccountApp.Resources.RolePermission
      source_attribute_on_join_resource :role_id
      destination_attribute_on_join_resource :permission_id
      public? true
    end

    has_many :menus, AccountApp.Resources.Menu do
      public? true
      no_attributes? true
      filter expr(is_nil(menu_id))
    end
  end

  def for_edit(role_id, actor) do
    {role, _role_permissions} = fetch_role_and_role_permissions(role_id, actor)

    Map.put(role, :permissions, [])
  end

  def fetch_role_and_role_permissions(role_id, actor) do
    role =
      __MODULE__
      |> Query.filter(id == ^role_id)
      |> Query.load([:role_permissions])
      |> Ash.read_one!(actor: actor)

    {Map.drop(role, [:role_permissions]), role.role_permissions}
  end
end
