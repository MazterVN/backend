defmodule Test.Settings.Grades.MonthsOfYearTest do
  use Sms.FeatureCase, async: true
  alias Sms.Support.Helpers

  describe "working with study-years feature by Tester Role" do
    setup do
      {:ok, created} = Helpers.create_months_of_year(0)
      {:ok, %{created: created}}
    end

    test "create new record", %{created: created} do
      assert_match(created.variables.input.id, created.data.result.id)
      assert_match(created.variables.input.name, created.data.result.name)
      assert_match(created.variables.input.language, created.data.result.language)

      list_struct = created.data.result.months_of_years
      list_map = created.variables.input.months_of_years

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list in khmer language" do
      doc = GeneratedGraphQL.list_months_of_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results)
    end

    test "list in english language" do
      doc = GeneratedGraphQL.list_months_of_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results)
    end

    test "search by en", %{created: created} do
      doc = GeneratedGraphQL.list_months_of_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], created.en_name),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :value, created.en_name)
    end

    test "search by km", %{created: created} do
      doc = GeneratedGraphQL.list_months_of_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], created.km_name),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_field_in_results(data.results, :value, created.km_name)
    end

    test "edit data by id", %{created: created} do
      doc = GeneratedGraphQL.edit_months_of_year()

      variables = %{
        id: created.id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(variables.id, data.id)
    end

    test "update existing record", %{created: created} do
      doc = GeneratedGraphQL.update_related_months_of_year()

      variables = %{
        id: created.id,
        input: %{
          id: created.id,
          name: "Master Record",
          language: "KM",
          months_of_years: [
            %{
              id: created.km_id,
              name: "បានកែប្រែ",
              language: "KM"
            },
            %{
              id: created.en_id,
              name: "Updated",
              language: "EN"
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
      assert_match(variables.input.name, data.result.name)
      assert_match(variables.input.language, data.result.language)

      list_struct = data.result.months_of_years
      list_map = variables.input.months_of_years

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
