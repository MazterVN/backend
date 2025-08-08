defmodule BuildingApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource BuildingApp.Resources.BuildingRoom
    resource BuildingApp.Resources.BuildingRoom.Version
    resource BuildingApp.Resources.BuildingRoomSeat
  end

  authorization do
    authorize :always
  end
end
