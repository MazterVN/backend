defmodule BuildingApp.Resources.BuildingRoom do
  use Ash.Resource,
    domain: BuildingApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ]

  postgres do
    table "building_rooms"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:building, :floor, :room_no], where: expr(is_nil(archived_at))
  end

  graphql do
    type :building_rooms

    queries do
      list :list_building_rooms, :list
      get :edit_building_room, :edit
    end

    mutations do
      create :create_related_upsert_building_room, :create_related_upsert
    end
  end

  archive do
    archive_related([
      :building_room_seats
    ])
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      domain: AccountApp.Api,
      public?: true,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:building_room_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :edit do
      prepare build(
                load: [
                  :building_room_seats
                ]
              )

      get? true
      get_by :id
    end

    create :create_related do
      argument :building_room_seats, {:array, :map}
      change manage_relationship(:building_room_seats, type: :direct_control)
    end

    update :update_related do
      argument :building_room_seats, {:array, :map}
      change manage_relationship(:building_room_seats, type: :direct_control)
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    create :create_related_upsert do
      upsert? true
      argument :building_room_seats, {:array, :map}
      change manage_relationship(:building_room_seats, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true, public?: true
    attribute :building, :string, allow_nil?: false, public?: true
    attribute :floor, :integer, allow_nil?: false, public?: true
    attribute :room_no, :string, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :building_room_seats, BuildingApp.Resources.BuildingRoomSeat, public?: true
  end

  calculations do
    calculate :full_building_room_name_calc,
              :string,
              expr(
                building <> ", " <> floor <> ", " <> room_no <> " (" <> seat_count <> " seats)"
              ),
              public?: true

    calculate :seat_count, :integer, expr(count(building_room_seats)), public?: true
  end
end
