defmodule Test.UserManagements.MenuTest do
  use Sms.FeatureCase, async: true

  describe "working with menu feature by Tester Role" do
    test "list" do
      doc = GeneratedGraphQL.list_root_menu()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      refute is_nil(data), "Expected the list to not be nil, but it was nil."

      assert length(data) > 0, "Expected the list to not be empty, but it was empty."
    end

    test "create related upsert" do
      doc = GeneratedGraphQL.create_related_upsert_menu()

      variables = %{
        input: %{
          menus: [
            %{
              id: Ash.UUID.generate(),
              icon_class: "icon-class",
              position: 9,
              gettext_id: "/testing-menus",
              path: "/testing-menus",
              permission_key: "menus:testing-menus",
              active_paths: [
                %{
                  id: Ash.UUID.generate(),
                  op: "EQ",
                  path: "/testing-menus"
                }
              ],
              menu_permissions: [
                %{
                  id: Ash.UUID.generate(),
                  permission_id: "594f88e1-7836-4f4e-ace0-2f73865e0bd2"
                },
                %{
                  id: Ash.UUID.generate(),
                  permission_id: "eca5721f-84ac-497a-a927-8fd06df79536"
                }
              ],
              menus: []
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

      actual = data.result
      expect = variables.input.menus |> hd()

      assert_match(expect.id, actual.id)
      assert_match(expect.position, actual.position)
      assert_match(expect.path, actual.path)
      assert_match(expect.icon_class, actual.icon_class)
      assert_match(expect.active_paths, actual.active_paths)
      assert_match(expect.gettext_id, actual.gettext_id)
      assert_match(expect.permission_key, actual.permission_key)
      assert_match(expect.menu_permissions, actual.menu_permissions)
    end
  end
end
