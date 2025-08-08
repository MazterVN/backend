defmodule Test.GpaConditionTest do
  use Sms.FeatureCase, async: true

  describe "working with gpa-condition feature by Tester Role" do
    test "create, list with search, update" do
      create_doc = GeneratedGraphQL.create_related_gpa_condition()

      create_variables = %{
        input: %{
          id: "6f4cf671-f4bb-43a7-8d8f-ae753486da97",
          name: "GPA 50 for Testing",
          description: "This is a test grade level",
          passed_gpa: 40,
          gpa_condition_details: [
            %{
              id: "ff425de5-37d8-4888-bbf1-ef579506c50f",
              start_cond_op: "<=",
              start_cond_value: 51,
              end_cond_op: ">",
              end_cond_value: 41,
              grade_level_id: "050c2432-e34c-4da0-8f2f-ae536178aaeb"
            },
            %{
              id: "11ce96b7-a255-4763-b760-f40f4b4a4149",
              start_cond_op: "<",
              start_cond_value: 45,
              end_cond_op: ">=",
              end_cond_value: 40,
              grade_level_id: "7c82b404-99e1-4d97-807b-7a517f81da56"
            },
            %{
              id: "efa92197-27ee-43cc-980f-f0d78488bd1b",
              start_cond_op: "<",
              start_cond_value: 40,
              end_cond_op: ">=",
              end_cond_value: 35,
              grade_level_id: "76b73f31-58f5-4390-addd-b542f568d37b"
            },
            %{
              id: "c535c2ff-a497-47d4-830a-af49e51c6c1c",
              start_cond_op: "<",
              start_cond_value: 35,
              end_cond_op: ">=",
              end_cond_value: 30,
              grade_level_id: "007a53d0-35c9-473d-98f3-353aad827e8b"
            },
            %{
              id: "59cefda3-1348-4fcb-8a59-98d8851d102d",
              start_cond_op: "<",
              start_cond_value: 30,
              end_cond_op: ">=",
              end_cond_value: 25,
              grade_level_id: "750f2b6c-c186-48bd-b533-6ae11bbb74ac"
            },
            %{
              id: "bf8827b2-185a-46f3-b6b7-985be5968bd5",
              start_cond_op: "<",
              start_cond_value: 25,
              end_cond_op: ">",
              end_cond_value: 0,
              grade_level_id: "1ea6bacc-50d0-4589-a99d-c8562641a255"
            },
            %{
              id: "4a115723-6f27-4567-8b46-e1e3b102d493",
              start_cond_op: "<",
              start_cond_value: 25,
              end_cond_op: ">",
              end_cond_value: 99,
              grade_level_id: "597ff26f-7015-4142-8604-465b2305e084"
            }
          ]
        }
      }

      create_data =
        Absinthe.data(
          create_doc,
          SmsWeb.GraphqlSchema,
          variables: create_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(create_variables.input.id, create_data.result.id)
      assert_match([], create_data.errors)

      list_doc = GeneratedGraphQL.list_gpa_condition()

      list_variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          search: [
            %{
              fields: [
                "name",
                "description"
              ],
              operator: "CONTAINS",
              key: "GPA 50 for Testing",
              ignore_case: true
            }
          ],
          requires_counts: true,
          sorted: [],
          where: []
        }
      }

      list_data =
        Absinthe.data(
          list_doc,
          SmsWeb.GraphqlSchema,
          variables: list_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_field_in_results(list_data.results, :id, create_variables.input.id)

      assert_field_in_results(
        list_data.results,
        "name",
        create_variables.input.name
      )

      assert_field_in_results(
        list_data.results,
        "description",
        create_variables.input.description
      )

      assert_field_in_results(
        list_data.results,
        "passed_gpa",
        create_variables.input.passed_gpa
      )

      edit_doc = GeneratedGraphQL.edit_gpa_condition()

      edit_data =
        Absinthe.data(
          edit_doc,
          SmsWeb.GraphqlSchema,
          variables: %{id: create_variables.input.id},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_variables.input.id, edit_data.id)
      assert_match(create_variables.input.name, edit_data.name)
      assert_match(create_variables.input.description, edit_data.description)
      assert_match(create_variables.input.passed_gpa, edit_data.passed_gpa)

      list_struct = edit_data.gpa_condition_details
      list_map = create_variables.input.gpa_condition_details
      assert_list_map_with_list_struct(list_map, list_struct)

      update_doc = GeneratedGraphQL.update_related_gpa_condition()

      update_variables = %{
        id: create_variables.input.id,
        input: %{
          id: create_variables.input.id,
          name: "GPA 50 for Testing Update",
          description: "This is a test grade level Update",
          passed_gpa: 50,
          gpa_condition_details: [
            %{
              id: "ff425de5-37d8-4888-bbf1-ef579506c50f",
              start_cond_op: "<",
              start_cond_value: 50,
              end_cond_op: ">=",
              end_cond_value: 45,
              grade_level_id: "1ea6bacc-50d0-4589-a99d-c8562641a255"
            },
            %{
              id: "11ce96b7-a255-4763-b760-f40f4b4a4149",
              start_cond_op: "<",
              start_cond_value: 45,
              end_cond_op: ">=",
              end_cond_value: 40,
              grade_level_id: "7c82b404-99e1-4d97-807b-7a517f81da56"
            },
            %{
              id: "efa92197-27ee-43cc-980f-f0d78488bd1b",
              start_cond_op: "<",
              start_cond_value: 40,
              end_cond_op: ">=",
              end_cond_value: 35,
              grade_level_id: "76b73f31-58f5-4390-addd-b542f568d37b"
            },
            %{
              id: "c535c2ff-a497-47d4-830a-af49e51c6c1c",
              start_cond_op: "<",
              start_cond_value: 35,
              end_cond_op: ">=",
              end_cond_value: 30,
              grade_level_id: "007a53d0-35c9-473d-98f3-353aad827e8b"
            },
            %{
              id: "59cefda3-1348-4fcb-8a59-98d8851d102d",
              start_cond_op: "<",
              start_cond_value: 30,
              end_cond_op: ">=",
              end_cond_value: 25,
              grade_level_id: "750f2b6c-c186-48bd-b533-6ae11bbb74ac"
            },
            %{
              id: "bf8827b2-185a-46f3-b6b7-985be5968bd5",
              start_cond_op: "<",
              start_cond_value: 25,
              end_cond_op: ">",
              end_cond_value: 0,
              grade_level_id: "050c2432-e34c-4da0-8f2f-ae536178aaeb"
            }
          ]
        }
      }

      update_data =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: update_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_variables.input.id, update_data.result.id)
      assert_match([], update_data.errors)
    end
  end
end
