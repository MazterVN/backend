defmodule Test.UserManagements.UserTest do
  use Sms.FeatureCase, async: true

  describe "working with users feature by Tester Role" do
    test "list" do
      doc = GeneratedGraphQL.list_users()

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
          :active,
          :super_user
        ]
      )
    end

    test "search by full_name" do
      doc = GeneratedGraphQL.list_users()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["full_name"], "Vanna Nak"),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :full_name, "Vanna Nak")
    end

    test "edit data by id" do
      doc = GeneratedGraphQL.edit_user()

      variables = %{
        id: "107552704872780721726"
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

    test "update existing record" do
      doc = GeneratedGraphQL.update_related_user()

      variables = %{
        id: "107552704872780721726",
        input: %{
          id: "107552704872780721726",
          email_or_phone: "nakvannamcu@gmail.com",
          active: true,
          super_user: true,
          full_name: "Nak Update",
          employee_id: nil,
          student_id: nil,
          bucket: "pks-nas",
          bucket_folder: "homes-backup/@DH-PKS/0/administrator-500/",
          user_roles: [
            %{
              id: "71d1abd2-56c1-4e69-88d7-905f95be1fa0",
              is_default: true,
              role_id: "622cedc7-fd75-4b1d-b70a-61b694c8b1e9"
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
          context: %{language: :en}
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.email_or_phone, data.result.email_or_phone)
      assert_match(variables.input.active, data.result.active)
      assert_match(variables.input.super_user, data.result.super_user)
      assert_match(variables.input.full_name, data.result.full_name)
      assert_match(variables.input.employee_id, data.result.employee_id)
      assert_match(variables.input.student_id, data.result.student_id)
      assert_match(variables.input.bucket, data.result.bucket)
      assert_match(variables.input.bucket_folder, data.result.bucket_folder)

      list_struct = data.result.user_roles
      list_map = variables.input.user_roles

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
