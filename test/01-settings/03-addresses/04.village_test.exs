defmodule Test.Settings.Addresses.VillageTest do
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

  @commune_doc GeneratedGraphQL.create_related_commune()

  @commune_name_km "ឃុំ"
  @commune_name_en "Commune"
  @commune_id_1 Ash.UUID.generate()
  @commune_id_2 Ash.UUID.generate()
  @commune_variables %{
    input: %{
      id: Ash.UUID.generate(),
      name: "Master Record",
      language: "KM",
      district_id: @district_variables.input.id,
      communes: [
        %{
          id: @commune_id_1,
          name: @commune_name_km,
          district_id: @district_variables.input.id,
          language: "KM"
        },
        %{
          id: @commune_id_2,
          name: @commune_name_en,
          district_id: @district_variables.input.id,
          language: "EN"
        }
      ]
    }
  }

  setup do
    Factory.seed(@province_doc, @province_variables, test_actor())
    Factory.seed(@district_doc, @district_variables, test_actor())
    Factory.seed(@commune_doc, @commune_variables, test_actor())

    :ok
  end

  @village_doc GeneratedGraphQL.create_related_village()

  @village_name_km "ភូមិ"
  @village_name_en "Village"
  @village_id_1 Ash.UUID.generate()
  @village_id_2 Ash.UUID.generate()
  @village_variables %{
    input: %{
      id: Ash.UUID.generate(),
      name: "Master Record",
      language: "KM",
      commune_id: @commune_variables.input.id,
      villages: [
        %{
          id: @village_id_1,
          name: @village_name_km,
          commune_id: @commune_variables.input.id,
          language: "KM"
        },
        %{
          id: @village_id_2,
          name: @village_name_en,
          commune_id: @commune_variables.input.id,
          language: "EN"
        }
      ]
    }
  }
  describe "working with villages feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @village_doc,
          SmsWeb.GraphqlSchema,
          variables: @village_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@village_variables.input.id, data.result.id)
      assert_match(@village_variables.input.name, data.result.name)
      assert_match(@village_variables.input.language, data.result.language)
      assert_match(@village_variables.input.commune_id, data.result.commune_id)

      list_struct = data.result.villages
      list_map = @village_variables.input.villages

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list districts in khmer language" do
      Factory.seed(@village_doc, @village_variables, test_actor())
      doc = GeneratedGraphQL.list_villages()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :commune])
    end

    test "list districts in english language" do
      Factory.seed(@village_doc, @village_variables, test_actor())
      doc = GeneratedGraphQL.list_villages()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :commune])
    end

    test "search by value" do
      Factory.seed(@village_doc, @village_variables, test_actor())
      doc = GeneratedGraphQL.list_villages()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], @village_name_en),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :value, @village_name_en)
    end

    test "edit data by id" do
      Factory.seed(@village_doc, @village_variables, test_actor())
      doc = GeneratedGraphQL.edit_village()

      variables = %{
        id: @village_variables.input.id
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

      assert_result_not_empty(data, [:id, :name, :language, :commune_id, :villages])
    end

    test "update existing record" do
      Factory.seed(@village_doc, @village_variables, test_actor())
      doc = GeneratedGraphQL.update_related_village()

      variables = %{
        id: @village_variables.input.id,
        input: %{
          id: @village_variables.input.id,
          name: "Master Record",
          language: "KM",
          commune_id: @commune_variables.input.id,
          villages: [
            %{
              id: @village_id_1,
              name: @village_name_km <> " កែប្រែ",
              commune_id: @commune_variables.input.id,
              language: "KM"
            },
            %{
              id: @village_id_2,
              name: @village_name_en <> " Update",
              commune_id: @commune_variables.input.id,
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
      assert_match(variables.input.commune_id, data.result.commune_id)

      list_struct = data.result.villages
      list_map = variables.input.villages

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
