defmodule Test.Timetables.TimetableTest do
  use Sms.FeatureCase, async: true

  describe "working with timetable feature by Tester Role" do
    test "get timetable-as-table" do
      doc = GeneratedGraphQL.get_timetable_as_table()

      variables = %{
        subject_grouping_id: "127d868b-e559-4657-bbf2-448096079deb",
        service_detail_id: "89aab0a7-971b-4e46-aa00-37459d36bf3d"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_result_not_empty(data, [
        :id,
        :times,
        :headers,
        :service_detail_id,
        :subject_grouping_id
      ])
    end

    test "list timetable-employee" do
      doc = GeneratedGraphQL.list_timetable_employees()

      variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          where: [
            %{
              isComplex: true,
              ignoreCase: false,
              condition: "AND",
              predicates: [
                %{
                  isComplex: false,
                  field: "timetables.id",
                  operator: "EQUAL",
                  value: "9a727e35-efea-4094-a914-2e239f70c38c",
                  ignoreCase: false
                },
                %{
                  isComplex: false,
                  field: "timetables.subjectGroupingId",
                  operator: "EQUAL",
                  value: "127d868b-e559-4657-bbf2-448096079deb",
                  ignoreCase: false
                },
                %{
                  isComplex: false,
                  field: "timetables.serviceDetailId",
                  operator: "EQUAL",
                  value: "89aab0a7-971b-4e46-aa00-37459d36bf3d",
                  ignoreCase: false
                }
              ]
            }
          ],
          requiresCounts: true,
          search: [],
          sorted: []
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_result_not_empty(data, [:count, :results])

      assert_results_not_empty(data.results, [
        :id,
        :subject_grouping_detail_id,
        :localized_type,
        :employee
      ])
    end

    test "create upsert timetable and timetable-employee" do
      timetable_doc = GeneratedGraphQL.bulk_create_upsert_timetable()

      id_for_timetable_employee = Ash.UUID.generate()

      create_timetable_variables = %{
        input: %{
          subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
          service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
          timetables: [
            %{
              id: id_for_timetable_employee,
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "73339534-f337-4950-98fd-270a97eaedba",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "3a43062a-3a33-4719-a592-46aef4b68012",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "523770b1-914a-4f37-9478-653cbb5bf42f",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "ee51561f-4d17-4f2f-bdfa-b111f182dc94",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "7fb13d75-ac90-406d-b460-d9a2a68fdfb6",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "8932bef2-b250-4730-ae85-24d73cf0dbab",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "226b60db-6ff3-478a-ae40-da47f523f40a",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "07d03da9-3520-48bf-852b-3040cbcd2f92",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "39e296a5-faf7-4244-84e5-89868256e28e",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "1e4ef1bc-702c-4df2-9345-2d754be1fb89",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "7728ee36-848b-4d2a-81be-cc497668ca7e",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "8288c40e-c2d1-4207-b9b9-640a7de5756c",
              start_time: "07:00:00",
              end_time: "07:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "c6bfe711-6d13-4832-a73e-b2f97dcf93b3",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "3a43062a-3a33-4719-a592-46aef4b68012",
              start_time: "08:00:00",
              end_time: "08:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "4d80988d-787e-4821-a3ca-2994ec490358",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
              start_time: "08:00:00",
              end_time: "08:45:00"
            },
            %{
              id: Ash.UUID.generate(),
              subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
              subject_grouping_detail_id: "02f0942f-c456-43d6-9d9a-76057da6554b",
              service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
              days_of_week_id: "226b60db-6ff3-478a-ae40-da47f523f40a",
              start_time: "08:00:00",
              end_time: "08:45:00"
            }
          ]
        }
      }

      create_timetable =
        Absinthe.data(
          timetable_doc,
          SmsWeb.GraphqlSchema,
          variables: create_timetable_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(
        create_timetable_variables.input.subject_grouping_id,
        create_timetable.result.subject_grouping_id
      )

      assert_match(
        create_timetable_variables.input.service_detail_id,
        create_timetable.result.service_detail_id
      )

      # End of create timetable

      timetable_emp_doc = GeneratedGraphQL.create_related_upsert_timetable_employee()

      create_timetable_emp_variables = %{
        input: %{
          id: Ash.UUID.generate(),
          employee_id: "e248ac0a-a37a-4307-8bf7-28387778dd4c",
          type: "DEFAULT",
          start_date: "2025-01-01",
          end_date: "2025-12-31",
          timetable_employee_timetables: [
            %{
              id: Ash.UUID.generate(),
              timetable_id: id_for_timetable_employee
            }
          ]
        }
      }

      create_timetable_emp =
        Absinthe.data(
          timetable_emp_doc,
          SmsWeb.GraphqlSchema,
          variables: create_timetable_emp_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_timetable_emp_variables.input.id, create_timetable_emp.result.id)
      assert_match(create_timetable_emp_variables.input.type, create_timetable_emp.result.type)

      assert_match(
        create_timetable_emp_variables.input.start_date,
        create_timetable_emp.result.start_date
      )

      assert_match(
        create_timetable_emp_variables.input.end_date,
        create_timetable_emp.result.end_date
      )

      assert_match(
        create_timetable_emp_variables.input.employee_id,
        create_timetable_emp.result.employee_id
      )

      list_struct = create_timetable_emp.result.timetable_employee_timetables
      list_map = create_timetable_emp_variables.input.timetable_employee_timetables

      assert_list_map_with_list_struct(list_map, list_struct)
      # Eand of create timetable-employee

      update_timetable_emp_variables = %{
        input: %{
          id: Ash.UUID.generate(),
          employee_id: "9bdd593d-2e02-4717-9b2e-3384108c9c7c",
          type: "ASSISTANT",
          start_date: "2025-01-01",
          end_date: "2025-12-31",
          timetable_employee_timetables: []
        }
      }

      update_timetable_emp =
        Absinthe.data(
          timetable_emp_doc,
          SmsWeb.GraphqlSchema,
          variables: update_timetable_emp_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(update_timetable_emp_variables.input.id, update_timetable_emp.result.id)
      assert_match(update_timetable_emp_variables.input.type, update_timetable_emp.result.type)

      assert_match(
        update_timetable_emp_variables.input.start_date,
        update_timetable_emp.result.start_date
      )

      assert_match(
        update_timetable_emp_variables.input.end_date,
        update_timetable_emp.result.end_date
      )

      assert_match(
        update_timetable_emp_variables.input.employee_id,
        update_timetable_emp.result.employee_id
      )

      list_struct = update_timetable_emp.result.timetable_employee_timetables
      list_map = update_timetable_emp_variables.input.timetable_employee_timetables

      assert_list_map_with_list_struct(list_map, list_struct)
      # End of update timetable-employee

      update_timetable_variables = %{
        input: %{
          subject_grouping_id: "662740bc-6bf5-45ba-b5cf-e0a49df5f304",
          service_detail_id: "438bb677-fa8e-4ced-a3c0-1fb68739bb28",
          timetables: Enum.drop(create_timetable_variables.input.timetables, -7)
        }
      }

      update_timetable =
        Absinthe.data(
          timetable_doc,
          SmsWeb.GraphqlSchema,
          variables: update_timetable_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(
        update_timetable_variables.input.subject_grouping_id,
        update_timetable.result.subject_grouping_id
      )

      assert_match(
        update_timetable_variables.input.service_detail_id,
        update_timetable.result.service_detail_id
      )

      # End of update timetable
    end
  end
end
