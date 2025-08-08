defmodule Test.SubjectGroupingTest do
  use Sms.FeatureCase, async: true

  describe "working with subject-grouping feature by Tester Role" do
    test "create, list with search, update" do
      create_doc = GeneratedGraphQL.create_related_subject_grouping()

      create_variables = %{
        input: %{
          id: "0bdf12b4-1a25-4781-a864-010cdd1910c6",
          study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
          gpa_condition_id: "ff3e570c-058b-4b44-937d-3e766051fa6e",
          gpa: 70,
          note: "This is a test subject grouping",
          subject_grouping_service_details: [
            %{
              id: "4b48edb5-e651-4866-909d-7a5f0607ead8",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
              service_detail_id: "9c67df9b-c899-4315-8cf7-5d478e982cdd"
            },
            %{
              id: "c19f1917-3fca-4c7d-a12e-8a17a46e5ff1",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
              service_detail_id: "91fa937e-1547-4bcc-8d47-94e6b24cd738"
            },
            %{
              id: "45619dd4-d919-4ad5-87c2-ccfbc46cd1ca",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
              service_detail_id: "e7e43236-22d5-4b0f-ae2a-1c56ccdff5be"
            }
          ],
          subject_grouping_details: [
            %{
              id: "a1852eb1-89bd-4935-85ad-11b293123755",
              subject_id: "bb1cf4f8-9439-4d6b-b3b7-3984d6ef41b6",
              score_type_id: "f8fc1ae4-37fa-4c6a-a5dc-c7b309651579",
              max_score: 70,
              sort_order: 1
            },
            %{
              id: "f1eb891f-bfce-4753-8c97-427433ab5563",
              subject_id: "c237a7d9-e2f0-44ca-a38b-ed5f99e6e5be",
              score_type_id: "f8fc1ae4-37fa-4c6a-a5dc-c7b309651579",
              max_score: 70,
              sort_order: 2
            },
            %{
              id: "8c25f39e-9f23-446e-9d03-16275bdadda5",
              subject_id: "ea6b8578-948a-4116-96b0-38eb41f1b427",
              score_type_id: "f8fc1ae4-37fa-4c6a-a5dc-c7b309651579",
              max_score: 70,
              sort_order: 3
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

      list_doc = GeneratedGraphQL.list_subject_grouping()

      list_variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          sorted: [
            %{
              name: "studyYear.value",
              direction: "DESCENDING"
            }
          ],
          search: [
            %{
              fields: ["studyYear.value", "note"],
              operator: "CONTAINS",
              key: "This is a test subject grouping",
              ignore_case: true
            }
          ],
          requires_counts: true,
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
        "study_year_id",
        create_variables.input.study_year_id
      )

      assert_field_in_results(
        list_data.results,
        "note",
        create_variables.input.note
      )

      assert_field_in_results(
        list_data.results,
        "gpa",
        create_variables.input.gpa
      )

      assert_field_in_results(
        list_data.results,
        "study_year.value",
        "២០១៩-២០២០"
      )

      edit_doc = GeneratedGraphQL.edit_subject_grouping()

      edit_data =
        Absinthe.data(
          edit_doc,
          SmsWeb.GraphqlSchema,
          variables: %{id: create_variables.input.id},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_variables.input.id, edit_data.id)
      assert_match(create_variables.input.note, edit_data.note)
      assert_match(create_variables.input.study_year_id, edit_data.study_year_id)
      assert_match(create_variables.input.gpa_condition_id, edit_data.gpa_condition_id)
      assert_match(create_variables.input.gpa, edit_data.gpa)

      list_struct_sgd = edit_data.subject_grouping_details
      list_map_sgd = create_variables.input.subject_grouping_details
      assert_list_map_with_list_struct(list_map_sgd, list_struct_sgd)

      list_struct_sgsd = edit_data.subject_grouping_service_details
      list_map_sgsd = create_variables.input.subject_grouping_service_details
      assert_list_map_with_list_struct(list_map_sgsd, list_struct_sgsd)

      update_doc = GeneratedGraphQL.update_related_subject_grouping()

      update_variables = %{
        id: "0bdf12b4-1a25-4781-a864-010cdd1910c6",
        input: %{
          id: "0bdf12b4-1a25-4781-a864-010cdd1910c6",
          study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
          gpa_condition_id: "ff3e570c-058b-4b44-937d-3e766051fa6e",
          gpa: 50,
          note: "This is a test subject grouping updated",
          subject_grouping_service_details: [
            %{
              id: "4b48edb5-e651-4866-909d-7a5f0607ead8",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
              service_detail_id: "726f28eb-8773-4a40-b274-a990907ad8d2"
            },
            %{
              id: "c19f1917-3fca-4c7d-a12e-8a17a46e5ff1",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
              service_detail_id: "91fa937e-1547-4bcc-8d47-94e6b24cd738"
            }
          ],
          subject_grouping_details: [
            %{
              id: "a1852eb1-89bd-4935-85ad-11b293123755",
              subject_id: "bb1cf4f8-9439-4d6b-b3b7-3984d6ef41b6",
              score_type_id: "7c922421-cac4-45a4-a1c3-93231582bcd7",
              max_score: 50,
              sort_order: 1
            },
            %{
              id: "f1eb891f-bfce-4753-8c97-427433ab5563",
              subject_id: "c237a7d9-e2f0-44ca-a38b-ed5f99e6e5be",
              score_type_id: "7c922421-cac4-45a4-a1c3-93231582bcd7",
              max_score: 50,
              sort_order: 2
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
