defmodule Test.UserManagements.RoleTest do
  use Sms.FeatureCase, async: true

  describe "working with roles feature by Tester Role" do
    test "list" do
      doc = GeneratedGraphQL.list_roles()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(
        data.results,
        [
          :id,
          :name,
          :description
        ]
      )
    end

    test "search by name" do
      doc = GeneratedGraphQL.list_roles()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["name", "description"], "Tester"),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :name, "Tester")
    end

    test "edit data by id" do
      doc = GeneratedGraphQL.edit_role()

      variables = %{
        id: "fb41ab44-8113-4173-adb1-3a0aa3fb62d7"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(variables.id, data.id)
    end

    test "create new record" do
      doc = GeneratedGraphQL.create_related_upsert_role()

      variables = %{
        input: %{
          id: Ash.UUID.generate(),
          name: "Testing Role",
          description: "Description for Testing Role",
          role_permissions: [
            %{
              id: Ash.UUID.generate(),
              permission_id: "594f88e1-7836-4f4e-ace0-2f73865e0bd2"
            },
            %{
              id: Ash.UUID.generate(),
              permission_id: "86ec504b-3db1-489e-aed5-333a711fb7c6"
            },
            %{
              id: Ash.UUID.generate(),
              permission_id: "cdf74c74-0698-46d5-8f6a-9293cebc17ac"
            },
            %{
              id: Ash.UUID.generate(),
              permission_id: "df4cfe85-db9f-46d7-9b0f-c2e7babbced4"
            },
            %{
              id: Ash.UUID.generate(),
              permission_id: "eca5721f-84ac-497a-a927-8fd06df79536"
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
      assert_match(variables.input.name, data.result.name)
      assert_match(variables.input.description, data.result.description)

      list_struct = data.result.role_permissions
      list_map = variables.input.role_permissions

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "update existing record" do
      doc = GeneratedGraphQL.create_related_upsert_role()

      variables = %{
        input: %{
          id: "fb41ab44-8113-4173-adb1-3a0aa3fb62d7",
          name: "Default student",
          description: "Default student role",
          role_permissions: [
            %{id: Ash.UUID.generate(), permission_id: "34134a0f-f277-4e90-a979-c5ccbc836ed2"},
            %{id: Ash.UUID.generate(), permission_id: "432d53c0-8bd8-40c7-8773-187e22d0f1ba"},
            %{id: Ash.UUID.generate(), permission_id: "162139be-3e7e-4dc4-9922-bed82e91ed8d"},
            %{id: Ash.UUID.generate(), permission_id: "8afd9408-c008-4a1f-85ba-d9c2bf5532c8"},
            %{id: Ash.UUID.generate(), permission_id: "1db72be6-45d9-4c04-b3a0-3110799ee231"},
            %{id: Ash.UUID.generate(), permission_id: "f3d4e343-578f-4336-b6ed-9533b588885c"},
            %{id: Ash.UUID.generate(), permission_id: "2ffa8075-2b08-4ad6-bd9e-3375368454df"},
            %{id: Ash.UUID.generate(), permission_id: "8508ac5f-05d8-4cb2-95ae-dde4d9336a36"},
            %{id: Ash.UUID.generate(), permission_id: "59bd2033-c83b-4407-a010-da6bdf4f9ff0"},
            %{id: Ash.UUID.generate(), permission_id: "225b6b47-83b8-4393-a66e-15933328e299"},
            %{id: Ash.UUID.generate(), permission_id: "87959cc2-29d2-4548-a072-688ff3bab7a2"},
            %{id: Ash.UUID.generate(), permission_id: "32959cf1-f6ca-41e9-9419-b2aa666f9216"},
            %{id: Ash.UUID.generate(), permission_id: "a91e4106-6cdf-4e66-b6ee-decad26a2deb"},
            %{id: Ash.UUID.generate(), permission_id: "d43599c1-fa76-4a98-ae37-5e3b6e2611a9"},
            %{id: Ash.UUID.generate(), permission_id: "629dde94-723f-45e3-b2ff-618021a6ca47"},
            %{id: Ash.UUID.generate(), permission_id: "ab41ee51-b4f8-4745-9c64-07e486743950"},
            %{id: Ash.UUID.generate(), permission_id: "ae765916-6bca-4f1d-bc4f-b99486b187e4"},
            %{id: Ash.UUID.generate(), permission_id: "bd73c6d5-ccfa-4b42-a700-2c2cf10ca83c"},
            %{id: Ash.UUID.generate(), permission_id: "842d95e2-bde9-4e33-ada9-3ff7d8787abf"},
            %{id: Ash.UUID.generate(), permission_id: "934c23f7-7ac6-48dd-bce4-ef6d6ba1ed10"},
            %{id: Ash.UUID.generate(), permission_id: "a8bc15cc-e9ed-4323-88e8-6099a1d1860e"},
            %{id: Ash.UUID.generate(), permission_id: "d75be366-3073-441b-a058-13c8d2dabe88"},
            %{id: Ash.UUID.generate(), permission_id: "ee318d06-0ac7-4d65-9a76-2fa1b90b5307"},
            %{id: Ash.UUID.generate(), permission_id: "c31e255e-9ad2-459d-b937-bd860f2eecc7"},
            %{id: Ash.UUID.generate(), permission_id: "7dd4679f-17e6-4a63-afaa-e448c2adbe03"},
            %{id: Ash.UUID.generate(), permission_id: "b7268672-1eaa-4fe4-9e83-645512be9176"},
            %{id: Ash.UUID.generate(), permission_id: "0533791d-ca40-4c8a-b7c0-2ad03c25854a"},
            %{id: Ash.UUID.generate(), permission_id: "955b7546-a8c3-408b-b01a-4db4f9ea005f"},
            %{id: Ash.UUID.generate(), permission_id: "d9b2d329-0b50-4fe5-80e0-2346f906cdad"},
            %{id: Ash.UUID.generate(), permission_id: "73809f04-11ea-4408-a22f-16738b98bf81"},
            %{id: Ash.UUID.generate(), permission_id: "2ca1b1fc-90e2-4464-b3f8-373d49801343"},
            %{id: Ash.UUID.generate(), permission_id: "68586e66-becd-4323-9557-0196460639c6"},
            %{id: Ash.UUID.generate(), permission_id: "eca5721f-84ac-497a-a927-8fd06df79536"},
            %{id: Ash.UUID.generate(), permission_id: "df4cfe85-db9f-46d7-9b0f-c2e7babbced4"},
            %{id: Ash.UUID.generate(), permission_id: "86ec504b-3db1-489e-aed5-333a711fb7c6"},
            %{id: Ash.UUID.generate(), permission_id: "cdf74c74-0698-46d5-8f6a-9293cebc17ac"},
            %{id: Ash.UUID.generate(), permission_id: "594f88e1-7836-4f4e-ace0-2f73865e0bd2"}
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
      assert_match(variables.input.name, data.result.name)
      assert_match(variables.input.description, data.result.description)

      list_struct = data.result.role_permissions
      list_map = variables.input.role_permissions

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
