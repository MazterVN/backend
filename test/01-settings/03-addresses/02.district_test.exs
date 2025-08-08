defmodule Test.Settings.Addresses.DistrictTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @province_doc GeneratedGraphQL.create_related_province()

  @province_name_km "ខេត្ត"
  @province_name_en "Province"
  @province_id_1 Ash.UUID.generate()
  @province_id_2 Ash.UUID.generate()
  @province_variables %{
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
  @district_doc GeneratedGraphQL.create_related_district()

  @district_name_km "ស្រុក"
  @district_name_en "District"
  @district_id_1 Ash.UUID.generate()
  @district_id_2 Ash.UUID.generate()
  @district_variables %{
    input: %{
      id: Ash.UUID.generate(),
      name: "Master Record",
      language: "KM",
      province_id: @province_variables.input.id,
      districts: [
        %{
          id: @district_id_1,
          name: @district_name_km,
          province_id: @province_variables.input.id,
          language: "KM"
        },
        %{
          id: @district_id_2,
          name: @district_name_en,
          province_id: @province_variables.input.id,
          language: "EN"
        }
      ]
    }
  }

  setup do
    Factory.seed(@province_doc, @province_variables, test_actor())

    :ok
  end

  describe "working with districts feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @district_doc,
          SmsWeb.GraphqlSchema,
          variables: @district_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@district_variables.input.id, data.result.id)
      assert_match(@district_variables.input.name, data.result.name)
      assert_match(@district_variables.input.language, data.result.language)
      assert_match(@district_variables.input.province_id, data.result.province_id)

      list_struct = data.result.districts
      list_map = @district_variables.input.districts

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list districts in khmer language" do
      Factory.seed(@district_doc, @district_variables, test_actor())
      doc = GeneratedGraphQL.list_districts()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :province])
    end

    test "list districts in english language" do
      Factory.seed(@district_doc, @district_variables, test_actor())
      doc = GeneratedGraphQL.list_districts()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :province])
    end

    test "search by value" do
      Factory.seed(@district_doc, @district_variables, test_actor())
      doc = GeneratedGraphQL.list_districts()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], @district_name_en),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :value, @district_name_en)
    end

    test "edit data by id" do
      Factory.seed(@district_doc, @district_variables, test_actor())
      doc = GeneratedGraphQL.edit_district()

      variables = %{
        id: @district_variables.input.id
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

      assert_result_not_empty(data, [:id, :name, :language, :province_id, :districts])
    end

    test "update existing record" do
      Factory.seed(@district_doc, @district_variables, test_actor())
      doc = GeneratedGraphQL.update_related_district()

      variables = %{
        id: @district_variables.input.id,
        input: %{
          id: @district_variables.input.id,
          name: "Master Record",
          language: "KM",
          province_id: @province_variables.input.id,
          districts: [
            %{
              id: @district_id_1,
              name: @district_name_km <> " កែប្រែ",
              province_id: @province_variables.input.id,
              language: "KM"
            },
            %{
              id: @district_id_2,
              name: @district_name_en <> " Update",
              province_id: @province_variables.input.id,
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
      assert_match(variables.input.province_id, data.result.province_id)

      list_struct = data.result.districts
      list_map = variables.input.districts

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
