defmodule BuildingApp.Resources.BuildingRoomSeat do
  use Ash.Resource,
    domain: BuildingApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "building_room_seats"
    repo Sms.Repo
  end

  graphql do
    type :building_room_seats

    queries do
      list :list_building_room_seats, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true, public?: true
    attribute :row, :integer, allow_nil?: false, public?: true
    attribute :column, :integer, allow_nil?: false, public?: true
    attribute :seat_no, :string, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :building_room, BuildingApp.Resources.BuildingRoom do
      public? true
    end
  end
end
