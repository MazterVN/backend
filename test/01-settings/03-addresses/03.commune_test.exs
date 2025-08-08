defmodule Test.Settings.Addresses.CommuneTest do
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

    :ok
  end

  describe "working with communes feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @commune_doc,
          SmsWeb.GraphqlSchema,
          variables: @commune_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@commune_variables.input.id, data.result.id)
      assert_match(@commune_variables.input.name, data.result.name)
      assert_match(@commune_variables.input.language, data.result.language)
      assert_match(@commune_variables.input.district_id, data.result.district_id)

      list_struct = data.result.communes
      list_map = @commune_variables.input.communes

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list districts in khmer language" do
      Factory.seed(@commune_doc, @commune_variables, test_actor())
      doc = GeneratedGraphQL.list_communes()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :district])
    end

    test "list districts in english language" do
      Factory.seed(@commune_doc, @commune_variables, test_actor())
      doc = GeneratedGraphQL.list_communes()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :value, :inserted_at, :district])
    end

    test "search by value" do
      Factory.seed(@commune_doc, @commune_variables, test_actor())
      doc = GeneratedGraphQL.list_communes()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["value"], @commune_name_en),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :value, @commune_name_en)
    end

    test "edit data by id" do
      Factory.seed(@commune_doc, @commune_variables, test_actor())
      doc = GeneratedGraphQL.edit_commune()

      variables = %{
        id: @commune_variables.input.id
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

      assert_result_not_empty(data, [:id, :name, :language, :district_id, :communes])
    end

    test "update existing record" do
      Factory.seed(@commune_doc, @commune_variables, test_actor())
      doc = GeneratedGraphQL.update_related_commune()

      variables = %{
        id: @commune_variables.input.id,
        input: %{
          id: @commune_variables.input.id,
          name: "Master Record",
          language: "KM",
          district_id: @district_variables.input.id,
          communes: [
            %{
              id: @commune_id_1,
              name: @commune_name_km <> " កែប្រែ",
              district_id: @district_variables.input.id,
              language: "KM"
            },
            %{
              id: @commune_id_2,
              name: @commune_name_en <> " Update",
              district_id: @district_variables.input.id,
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
      assert_match(variables.input.district_id, data.result.district_id)

      list_struct = data.result.communes
      list_map = variables.input.communes

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
