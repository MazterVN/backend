defmodule Test.Settings.Services.ServiceTest do
  use Sms.FeatureCase, async: true
  alias Sms.Support.Helpers

  describe "working with services feature by Tester Role" do
    setup do
      {:ok, created} = Helpers.create_service(0)
      {:ok, %{created: created}}
    end

    test "create new record", %{created: created} do
      assert_match(created.variables.input.id, created.data.result.id)
      assert_match(created.variables.input.name, created.data.result.name)
      assert_match(created.variables.input.type, created.data.result.type)
      assert_match(created.variables.input.description, created.data.result.description)
      assert_match(created.variables.input.study_year_id, created.data.result.study_year_id)
      assert_match(created.variables.input.begins_at, created.data.result.begins_at)
      assert_match(created.variables.input.ends_at, created.data.result.ends_at)

      list_struct_service_details = created.data.result.service_details
      list_map_service_details = created.variables.input.service_details

      assert_list_map_with_list_struct(list_map_service_details, list_struct_service_details)

      list_struct_service_fees = created.data.result.service_fees
      list_map_service_fees = created.variables.input.service_fees

      assert_list_map_with_list_struct(list_map_service_fees, list_struct_service_fees)
    end

    test "list services" do
      doc = GeneratedGraphQL.list_service_settings()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(
        data.results,
        [
          :id,
          :name,
          :type,
          :description,
          :inserted_at,
          :study_year_id,
          :begins_at,
          :ends_at
        ]
      )
    end

    test "search by name", %{created: created} do
      doc = GeneratedGraphQL.list_service_settings()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["name"], created.variables.input.name),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :name, created.variables.input.name)
    end

    test "search by description", %{created: created} do
      doc = GeneratedGraphQL.list_service_settings()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["description"], created.variables.input.description),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :description, created.variables.input.description)
    end

    test "edit data by id", %{created: created} do
      doc = GeneratedGraphQL.edit_service_setting()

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

      assert_result_not_empty(data, [
        :id,
        :name,
        :type,
        :description,
        :study_year_id,
        :begins_at,
        :ends_at
      ])
    end

    test "update existing record", %{created: created} do
      doc = GeneratedGraphQL.create_related_upsert_service()

      {:ok, study_year} = Helpers.create_study_year(1)

      variables = %{
        input: %{
          id: created.id,
          name: created.variables.input.name <> " កែប្រែ",
          description: created.variables.input.description <> " កែប្រ",
          begins_at: "2000-01-01",
          ends_at: "2001-12-31",
          study_year_id: study_year.id,
          type: "GRADE",
          service_details: [
            %{
              id: Enum.at(created.service_detail_ids, 0),
              service_name_id: Enum.at(created.service_names, 0).id
            },
            %{
              id: Enum.at(created.service_detail_ids, 1),
              service_name_id: Enum.at(created.service_names, 3).id
            }
          ],
          service_fees: [
            %{
              id: Enum.at(created.service_fee_ids, 0),
              month_repeat: 1,
              price: 3,
              fixed_discount: 1
            },
            %{
              id: Enum.at(created.service_fee_ids, 1),
              month_repeat: 3,
              price: 9,
              fixed_discount: 3
            },
            %{
              id: Enum.at(created.service_fee_ids, 2),
              month_repeat: 6,
              price: 18,
              fixed_discount: 6
            },
            %{
              id: Enum.at(created.service_fee_ids, 3),
              month_repeat: 12,
              price: 36,
              fixed_discount: 1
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
      assert_match(variables.input.type, data.result.type)
      assert_match(variables.input.description, data.result.description)
      assert_match(variables.input.study_year_id, data.result.study_year_id)
      assert_match(variables.input.begins_at, data.result.begins_at)
      assert_match(variables.input.ends_at, data.result.ends_at)

      list_struct_service_details = data.result.service_details
      list_map_service_details = variables.input.service_details

      assert_list_map_with_list_struct(list_map_service_details, list_struct_service_details)

      list_struct_service_fees = data.result.service_fees
      list_map_service_fees = variables.input.service_fees

      assert_list_map_with_list_struct(list_map_service_fees, list_struct_service_fees)
    end
  end
end
