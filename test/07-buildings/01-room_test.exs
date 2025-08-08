defmodule Test.Buildings.RoomTest do
  use Sms.FeatureCase, async: true

  describe "working with room feature by Tester Role" do
    test "list by graphql" do
      doc = GeneratedGraphQL.list_building_rooms()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :building, :floor, :room_no, :seat_count])
    end

    test "search by value" do
      doc = GeneratedGraphQL.list_building_rooms()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables:
            datamanager_config(
              [
                "building",
                "room_no"
              ],
              "B3001"
            ),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_field_in_results(data.results, :room_no, "B3001")
    end

    test "create new record" do
      doc = GeneratedGraphQL.create_related_upsert_building_room()

      variables = %{
        input: %{
          id: Ash.UUID.generate(),
          building: "Building Test",
          floor: 3,
          room_no: "B.D3001",
          building_room_seats: [
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 1,
              seat_no: "1A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 1,
              seat_no: "2A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 1,
              seat_no: "3A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 1,
              seat_no: "4A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 1,
              seat_no: "5A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 1,
              seat_no: "6A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 2,
              seat_no: "1B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 2,
              seat_no: "2B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 2,
              seat_no: "3B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 2,
              seat_no: "4B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 2,
              seat_no: "5B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 2,
              seat_no: "6B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 4,
              seat_no: "1C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 4,
              seat_no: "2C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 4,
              seat_no: "3C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 4,
              seat_no: "4C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 4,
              seat_no: "5C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 4,
              seat_no: "6C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 5,
              seat_no: "1D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 5,
              seat_no: "2D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 5,
              seat_no: "3D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 5,
              seat_no: "4D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 5,
              seat_no: "5D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 5,
              seat_no: "6D"
            }
          ]
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.building, data.result.building)
      assert_match(variables.input.floor, data.result.floor)
      assert_match(variables.input.room_no, data.result.room_no)

      list_struct = data.result.building_room_seats
      list_map = variables.input.building_room_seats

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "edit data by id" do
      doc = GeneratedGraphQL.edit_building_room()

      variables = %{
        id: "36e280d0-375a-47b0-95a4-990058b388c2"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [:id, :building, :floor, :room_no, :building_room_seats])
    end

    test "update existing record" do
      doc = GeneratedGraphQL.create_related_upsert_building_room()

      variables = %{
        input: %{
          id: Ash.UUID.generate(),
          building: "B Update",
          floor: 3,
          room_no: "B3001",
          building_room_seats: [
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 1,
              seat_no: "1A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 1,
              seat_no: "2A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 1,
              seat_no: "3A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 1,
              seat_no: "4A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 1,
              seat_no: "5A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 1,
              seat_no: "6A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 2,
              seat_no: "1B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 2,
              seat_no: "2B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 2,
              seat_no: "3B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 2,
              seat_no: "4B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 2,
              seat_no: "5B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 2,
              seat_no: "6B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 6,
              seat_no: "1E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 6,
              seat_no: "2E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 6,
              seat_no: "3E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 6,
              seat_no: "4E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 6,
              seat_no: "5E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 6,
              seat_no: "6E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 7,
              seat_no: "1F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 7,
              seat_no: "2F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 7,
              seat_no: "3F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 7,
              seat_no: "4F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 7,
              seat_no: "5F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 6,
              column: 7,
              seat_no: "6F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 3,
              seat_no: "1C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 3,
              seat_no: "2C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 3,
              seat_no: "3C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 3,
              seat_no: "4C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 3,
              seat_no: "5C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 1,
              column: 5,
              seat_no: "1D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 2,
              column: 5,
              seat_no: "2D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 3,
              column: 5,
              seat_no: "3D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 4,
              column: 5,
              seat_no: "4D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 5,
              column: 5,
              seat_no: "5D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 1,
              seat_no: "7A"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 2,
              seat_no: "7B"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 3,
              seat_no: "6C"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 4,
              seat_no: "1D"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 5,
              seat_no: "6E"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 6,
              seat_no: "7F"
            },
            %{
              id: Ash.UUID.generate(),
              row: 8,
              column: 7,
              seat_no: "7G"
            },
            %{
              id: Ash.UUID.generate(),
              row: 7,
              column: 4,
              seat_no: "2D"
            }
          ]
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.floor, data.result.floor)
      assert_match(variables.input.building, data.result.building)
      assert_match(variables.input.room_no, data.result.room_no)

      list_struct = data.result.building_room_seats
      list_map = variables.input.building_room_seats

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
