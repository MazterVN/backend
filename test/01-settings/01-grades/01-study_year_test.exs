defmodule Test.Settings.Grades.StudyYearTest do
  use Sms.FeatureCase, async: true
  alias Sms.Support.Helpers

  describe "working with study-years feature by Tester Role" do
    setup do
      {:ok, created} = Helpers.create_study_year(0)
      {:ok, created: created}
    end

    test "create new record", %{created: created} do
      assert_match(created.variables.input.id, created.data.result.id)
      assert_match(created.variables.input.name, created.data.result.name)
      assert_match(created.variables.input.language, created.data.result.language)
      assert_match(created.variables.input.begins_at, created.data.result.begins_at)
      assert_match(created.variables.input.ends_at, created.data.result.ends_at)

      list_struct = created.data.result.study_years
      list_map = created.variables.input.study_years

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list in khmer language" do
      doc = GeneratedGraphQL.list_study_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :value, :begins_at, :ends_at, :inserted_at])
    end

    test "list in english language" do
      doc = GeneratedGraphQL.list_study_years()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :value, :begins_at, :ends_at, :inserted_at])
    end

    test "search by en", %{created: created} do
      doc = GeneratedGraphQL.list_study_years()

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
      doc = GeneratedGraphQL.list_study_years()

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
      doc = GeneratedGraphQL.edit_study_year()

      variables = %{
        id: created.id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)
    end

    test "update existing record", %{created: created} do
      doc = GeneratedGraphQL.update_related_study_year()

      begins_at = "2002-01-01"
      ends_at = "2003-12-31"

      variables = %{
        id: created.id,
        input: %{
          id: created.id,
          name: "Master Record",
          language: "KM",
          begins_at: begins_at,
          ends_at: ends_at,
          study_years: [
            %{
              id: created.km_id,
              name: "២០០២-២០០៣",
              language: "KM",
              begins_at: begins_at,
              ends_at: ends_at
            },
            %{
              id: created.en_id,
              name: "2002-2003",
              language: "EN",
              begins_at: begins_at,
              ends_at: ends_at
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
      assert_match(variables.input.language, data.result.language)
      assert_match(variables.input.begins_at, data.result.begins_at)
      assert_match(variables.input.ends_at, data.result.ends_at)

      list_struct = data.result.study_years
      list_map = variables.input.study_years

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
