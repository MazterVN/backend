defmodule Test.Parents.ParentTest do
  use Sms.FeatureCase, async: true

  describe "working with employee feature by Tester Role" do
    test "list by graphql" do
      doc = GeneratedGraphQL.list_parents()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :name, :latin, :tel])
    end

    test "search by value" do
      doc = GeneratedGraphQL.list_parents()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables:
            datamanager_config(
              [
                "name",
                "latin",
                "localizedJob",
                "localizedType",
                "tel"
              ],
              "សួន ស៊ីនាង"
            ),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_field_in_results(data.results, :name, "សួន ស៊ីនាង")
    end

    test "create new record" do
      doc = GeneratedGraphQL.create_upsert_parent()

      variables = %{
        input: %{
          id: Ash.UUID.generate(),
          name: "តេស្ដ អាណាព្យាបាល",
          latin: "Test Parent",
          type: "FATHER",
          job: "SELLER",
          tel: "0123456789"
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
      assert_match(variables.input.latin, data.result.latin)
      assert_match(variables.input.type, data.result.type)
      assert_match(variables.input.job, data.result.job)
      assert_match(variables.input.tel, data.result.tel)
    end

    test "edit data by id" do
      doc = GeneratedGraphQL.edit_parent()

      variables = %{
        id: "19f3f677-03fb-4ce9-a8d1-cd3060f7bfe6"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [:name, :latin, :type, :job, :tel])
    end

    test "update existing record" do
      doc = GeneratedGraphQL.create_upsert_parent()

      variables = %{
        input: %{
          id: "19f3f677-03fb-4ce9-a8d1-cd3060f7bfe6",
          name: "តេស្ដ អាណាព្យាបាល កែប្រែ",
          latin: "Test Parent Update",
          type: "MOTHER",
          job: "DOCTOR",
          tel: "0123456789"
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
      assert_match(variables.input.latin, data.result.latin)
      assert_match(variables.input.type, data.result.type)
      assert_match(variables.input.job, data.result.job)
      assert_match(variables.input.tel, data.result.tel)
    end
  end
end
