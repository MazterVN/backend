defmodule Test.CheckInAttendanceTest do
  use Sms.FeatureCase, async: true
  import Sms.Factory

  @subject_grouping_id "fa96241b-4668-4683-b704-1e9dc098b5fb"
  @service_detail_id "d30ce352-b637-4530-999a-ad4c70dd8f13"
  @subject_grouping_detail_id_1 "4893a2a7-c722-4d92-b15d-c9e1584b3411"

  @days_of_week %{
    monday: "3a43062a-3a33-4719-a592-46aef4b68012",
    tuesday: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
    wednesday: "7fb13d75-ac90-406d-b460-d9a2a68fdfb6",
    thursday: "226b60db-6ff3-478a-ae40-da47f523f40a",
    friday: "39e296a5-faf7-4244-84e5-89868256e28e",
    saturday: "7728ee36-848b-4d2a-81be-cc497668ca7e",
    sunday: "8288c40e-c2d1-4207-b9b9-640a7de5756c"
  }

  @time_range %{
    start_time: "07:00:00",
    end_time: "08:00:00"
  }

  @morning_timetables [
                        %{
                          id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
                          daysOfWeekId: @days_of_week.monday
                        },
                        %{
                          id: "62afa54f-74ce-4e59-bcad-f6501cf1ec76",
                          daysOfWeekId: @days_of_week.tuesday
                        },
                        %{
                          id: "822cbe81-9fc7-4fa5-8b76-a1af8a12bcb2",
                          daysOfWeekId: @days_of_week.wednesday
                        },
                        %{
                          id: "6b5473d4-8515-4bd8-af54-ea79f4171e68",
                          daysOfWeekId: @days_of_week.thursday
                        },
                        %{
                          id: "5a270314-451d-41e2-9340-3008ca602895",
                          daysOfWeekId: @days_of_week.friday
                        },
                        %{
                          id: "22521f9b-a186-468a-bf97-95f1b768eee9",
                          daysOfWeekId: @days_of_week.saturday
                        },
                        %{
                          id: "ed3251c1-8b7b-4a83-b154-a540add63e2e",
                          daysOfWeekId: @days_of_week.sunday
                        }
                      ]
                      |> Enum.map(fn timetable ->
                        Map.merge(timetable, @time_range)
                        |> Map.put(:subject_grouping_id, @subject_grouping_id)
                        |> Map.put(:subject_grouping_detail_id, @subject_grouping_detail_id_1)
                        |> Map.put(:service_detail_id, @service_detail_id)
                      end)

  @start_date "2025-01-01"
  @end_date "2025-12-31"

  describe "teacher" do
    test "checkin" do
      timetable_vars = %{
        input: %{
          subject_grouping_id: @subject_grouping_id,
          service_detail_id: @service_detail_id,
          timetables: @morning_timetables
        }
      }

      seed(GeneratedGraphQL.bulk_create_upsert_timetable(), timetable_vars, test_actor())

      timetable_emp_vars =
        %{
          input: %{
            id: "ee5a6cb1-b389-4c7c-9c75-675ea00da7a3",
            employee_id: "e248ac0a-a37a-4307-8bf7-28387778dd4c",
            type: "DEFAULT",
            start_date: @start_date,
            end_date: @end_date,
            timetable_employee_timetables: [
              %{
                id: "52ebfe6b-fd7b-47fb-be20-09efab2fe160",
                timetable_id: "22521f9b-a186-468a-bf97-95f1b768eee9"
              },
              %{
                id: "8f178ffd-625c-4527-a740-59552e4d191b",
                timetable_id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7"
              },
              %{
                id: "e3020663-16c7-4f87-8bfd-bd40a69b533f",
                timetable_id: "5a270314-451d-41e2-9340-3008ca602895"
              },
              %{
                id: "7aa49286-5982-404a-8ea6-3a2a47b56712",
                timetable_id: "62afa54f-74ce-4e59-bcad-f6501cf1ec76"
              },
              %{
                id: "dadbb7a7-0895-4c83-aae5-f605eebe8f8c",
                timetable_id: "6b5473d4-8515-4bd8-af54-ea79f4171e68"
              },
              %{
                id: "a1cd01d0-76b3-430f-8204-a72a8e90e13e",
                timetable_id: "822cbe81-9fc7-4fa5-8b76-a1af8a12bcb2"
              },
              %{
                id: "920dfc26-7fd7-4b38-9026-50f453fc5195",
                timetable_id: "ed3251c1-8b7b-4a83-b154-a540add63e2e"
              }
            ]
          }
        }

      seed(
        GeneratedGraphQL.create_related_upsert_timetable_employee(),
        timetable_emp_vars,
        test_actor()
      )

      timetable_id = Enum.at(@morning_timetables, 0).id

      filter_date = "2025-01-06"

      list_with_attendance_vars =
        %{
          timetable_id: timetable_id,
          filter_date: filter_date
        }

      list_with_attendance_data =
        Absinthe.data(
          GeneratedGraphQL.list_student_service_with_attendance(),
          SmsWeb.GraphqlSchema,
          variables: list_with_attendance_vars,
          actor: test_actor(),
          context: %{
            language: :km,
            timetable_id: timetable_id,
            filter_date: Date.from_iso8601!(filter_date)
          }
        )

      results = list_with_attendance_data.results

      update_doc = GeneratedGraphQL.update_related_student_attendance()

      first_vars = %{
        id: Enum.at(results, 0).attendance.id,
        input: %{
          id: Enum.at(results, 0).attendance.id,
          datetime: "2025-01-06T00:30:00Z",
          is_absent: true,
          late_time: 0,
          note: "ខ្ចិលចូលរៀន",
          student_service_id: Enum.at(results, 0).attendance.student_service_id,
          timetable_id: Enum.at(results, 0).attendance.timetable_id,
          type: "ABSENT",
          draft_at: nil,
          checked: true,
          attachments: []
        }
      }

      first_data =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: first_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(first_vars.id, first_data.result.id)
      assert_match([], first_data.errors)

      second_vars = %{
        id: Enum.at(results, 1).attendance.id,
        input: %{
          id: Enum.at(results, 1).attendance.id,
          datetime: "2025-01-06T00:30:00Z",
          is_absent: false,
          late_time: 15,
          note: "ស្ទះផ្លូវ",
          student_service_id: Enum.at(results, 1).attendance.student_service_id,
          timetable_id: Enum.at(results, 1).attendance.timetable_id,
          type: "PRESENT_LATE",
          draft_at: nil,
          checked: true,
          attachments: []
        }
      }

      second_data =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: second_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(second_vars.id, second_data.result.id)
      assert_match([], second_data.errors)

      third_vars = %{
        id: Enum.at(results, 2).attendance.id,
        input: %{
          id: Enum.at(results, 2).attendance.id,
          datetime: "2025-01-06T00:30:00Z",
          is_absent: false,
          late_time: 0,
          note: nil,
          student_service_id: Enum.at(results, 2).attendance.student_service_id,
          timetable_id: Enum.at(results, 2).attendance.timetable_id,
          type: "PRESENT",
          draft_at: nil,
          checked: true,
          attachments: []
        }
      }

      third_data =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: third_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(third_vars.id, third_data.result.id)
      assert_match([], third_data.errors)

      %{results: results} =
        Absinthe.data(
          GeneratedGraphQL.list_student_service_with_attendance_to_verify(),
          SmsWeb.GraphqlSchema,
          variables: list_with_attendance_vars,
          actor: test_actor(),
          context: %{
            language: :km,
            timetable_id: timetable_id,
            filter_date: Date.from_iso8601!(filter_date)
          }
        )

      assert_match(first_vars.input, Enum.at(results, 0).attendance)
      assert_match(second_vars.input, Enum.at(results, 1).attendance)
      assert_match(third_vars.input, Enum.at(results, 2).attendance)
    end
  end
end
