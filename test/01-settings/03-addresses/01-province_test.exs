defmodule Test.Settings.Addresses.ProvinceTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_related_province()

  @province_name_km "ខេត្ត"
  @province_name_en "Province"
  @province_id_1 Ash.UUID.generate()
  @province_id_2 Ash.UUID.generate()
  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      name: "Master Record",
      language: "KM",
      provinces: [
        %{
          id: @province_id_1,
          name: @province_name_km,
          language: "KM"
        },
        %{
          id: @province_id_2,
          name: @province_name_en,
          language: "EN"
        }
      ]
    }
  }

  describe "working with provinces feature by Tester Role" do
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
      assert_match(@create_variables.input.name, data.result.name)
      assert_match(@create_variables.input.language, data.result.language)

      list_struct = data.result.provinces
      list_map = @create_variables.input.provinces

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list provinces in khmer language" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_provinces()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at])
    end

    test "list provinces in english language" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_provinces()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_provinces()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], @province_name_en),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :value, @province_name_en)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_province()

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
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.update_related_province()

      variables = %{
        id: @create_variables.input.id,
        input: %{
          id: @create_variables.input.id,
          name: "Master Record",
          language: "KM",
          provinces: [
            %{
              id: @province_id_1,
              name: @province_name_km <> "កែប្រែ",
              language: "KM"
            },
            %{
              id: @province_id_2,
              name: @province_name_en <> " UPDATE",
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

      list_struct = data.result.provinces
      list_map = variables.input.provinces

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
