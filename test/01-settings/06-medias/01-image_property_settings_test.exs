defmodule Test.Settings.Medias.ImagePropertySetting do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_upsert_image_property_setting()

  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      use_with: "PRINT_INFO",
      width: 2080,
      height: 720
    }
  }
  describe "working with image_property_settings feature by Tester Role" do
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
      assert_match(@create_variables.input.use_with, data.result.use_with)
      assert_match(@create_variables.input.width, data.result.width)
      assert_match(@create_variables.input.height, data.result.height)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_image_property_setting()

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

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [:id, :use_with, :width, :height])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_image_property_setting()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          use_with: "PRINT_INVOICE",
          width: 2160,
          height: 1440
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
      assert_match(variables.input.use_with, data.result.use_with)
      assert_match(variables.input.width, data.result.width)
      assert_match(variables.input.height, data.result.height)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_image_property_settings()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :use_with, :width, :height])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_image_property_settings()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["use_with"], @create_variables.input.use_with),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :use_with, @create_variables.input.use_with)
    end
  end
end
