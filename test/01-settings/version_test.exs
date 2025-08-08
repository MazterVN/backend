defmodule Test.Settings.VersionTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_upsert_version()

  @platform "BACKEND_API"
  @app_name "test_app"
  @version "v999.0.999"
  @create_released "1997-01-01"
  @create_changes "# Hello I'm Tester"
  @update_released "2997-02-02"
  @update_changes "# Hello I'm Tester Update"
  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      draft: false,
      platform: @platform,
      app_name: @app_name,
      version: @version,
      released: @create_released,
      changes: @create_changes
    }
  }

  describe "working with versions feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@create_variables.input.id, data.result.id)
      assert_match(@create_variables.input.draft, data.result.draft)
      assert_match(@create_variables.input.platform, data.result.platform)
      assert_match(@create_variables.input.app_name, data.result.app_name)
      assert_match(@create_variables.input.version, data.result.version)
      assert_match(@create_variables.input.released, data.result.released)
      assert_match(@create_variables.input.changes, data.result.changes)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_versions()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [
        :id,
        :version,
        :draft,
        :released,
        :localized_platform,
        :app_name
      ])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_versions()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["version"], @version),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :version, @version)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_version()

      variables = %{
        id: @create_variables.input.id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_result_not_empty(data, [
        :id,
        :version,
        :draft,
        :released,
        :platform,
        :app_name
      ])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_version()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          draft: false,
          platform: @platform,
          app_name: @app_name,
          version: @version,
          released: @update_released,
          changes: @update_changes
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
      assert_match(variables.input.draft, data.result.draft)
      assert_match(variables.input.released, data.result.released)
      assert_match(variables.input.changes, data.result.changes)
    end
  end
end
