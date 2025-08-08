defmodule Test.SingleAttendanceTest do
  use Sms.FeatureCase, async: true
  import Sms.Factory

  @timetable_vars %{
    input: %{
      subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
      service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
      timetables: [
        %{
          id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "3a43062a-3a33-4719-a592-46aef4b68012",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "62afa54f-74ce-4e59-bcad-f6501cf1ec76",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "822cbe81-9fc7-4fa5-8b76-a1af8a12bcb2",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "7fb13d75-ac90-406d-b460-d9a2a68fdfb6",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "6b5473d4-8515-4bd8-af54-ea79f4171e68",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "226b60db-6ff3-478a-ae40-da47f523f40a",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "5a270314-451d-41e2-9340-3008ca602895",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "39e296a5-faf7-4244-84e5-89868256e28e",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "22521f9b-a186-468a-bf97-95f1b768eee9",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "7728ee36-848b-4d2a-81be-cc497668ca7e",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "ed3251c1-8b7b-4a83-b154-a540add63e2e",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "4893a2a7-c722-4d92-b15d-c9e1584b3411",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "8288c40e-c2d1-4207-b9b9-640a7de5756c",
          start_time: "07:00:00",
          end_time: "08:45:00"
        },
        %{
          id: "f60efedf-49ce-45dc-8aa3-3a712d70dffa",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "3a43062a-3a33-4719-a592-46aef4b68012",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "c1185304-d930-4ba4-a340-1923a6faae2d",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "ee7064b4-af33-4884-9d70-aed7d5e13f6b",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "7fb13d75-ac90-406d-b460-d9a2a68fdfb6",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "9ba7aed6-2b29-48fc-be3d-7d48fe9ebb0f",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "226b60db-6ff3-478a-ae40-da47f523f40a",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "e45fce0f-838f-43e7-ad75-694a3b35df9e",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "39e296a5-faf7-4244-84e5-89868256e28e",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "c931622a-401b-450c-9fcf-1293f689d695",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "7728ee36-848b-4d2a-81be-cc497668ca7e",
          start_time: "09:00:00",
          end_time: "10:45:00"
        },
        %{
          id: "1f96dd11-22ad-4662-8316-41f1c8a9ba81",
          subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
          subject_grouping_detail_id: "1e8f7bd2-7c34-4523-8efd-d876e2a35240",
          service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13",
          days_of_week_id: "8288c40e-c2d1-4207-b9b9-640a7de5756c",
          start_time: "09:00:00",
          end_time: "10:45:00"
        }
      ]
    }
  }

  @first_timetable_employee_vars %{
    input: %{
      id: "ee5a6cb1-b389-4c7c-9c75-675ea00da7a3",
      employee_id: "e248ac0a-a37a-4307-8bf7-28387778dd4c",
      type: "DEFAULT",
      start_date: "2025-01-01",
      end_date: "2025-12-31",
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

  @second_timetable_employee_vars %{
    input: %{
      id: "e7b8e8ea-d58b-4d6a-be71-42056d4d398f",
      employee_id: "20671cd3-7931-413e-9a2a-56c56d1d605d",
      type: "DEFAULT",
      start_date: "2025-01-01",
      end_date: "2025-12-31",
      timetable_employee_timetables: [
        %{
          id: "be4910a5-33d6-4869-8d2f-05e99e2bf926",
          timetable_id: "1f96dd11-22ad-4662-8316-41f1c8a9ba81"
        },
        %{
          id: "196da3be-0296-41de-9ce4-03301248c0ab",
          timetable_id: "9ba7aed6-2b29-48fc-be3d-7d48fe9ebb0f"
        },
        %{
          id: "801276dc-2716-442e-9f62-7531c2f3304d",
          timetable_id: "c1185304-d930-4ba4-a340-1923a6faae2d"
        },
        %{
          id: "72bf1b0f-9896-43fd-ba61-e2f620fd5393",
          timetable_id: "c931622a-401b-450c-9fcf-1293f689d695"
        },
        %{
          id: "9ceadcab-2293-475a-a0bd-3759c11356e1",
          timetable_id: "e45fce0f-838f-43e7-ad75-694a3b35df9e"
        },
        %{
          id: "6ed12e0d-2244-40e0-8fe1-effc752cd3d6",
          timetable_id: "ee7064b4-af33-4884-9d70-aed7d5e13f6b"
        },
        %{
          id: "c0b55cbb-fa68-4afa-8d06-7d95427e75b1",
          timetable_id: "f60efedf-49ce-45dc-8aa3-3a712d70dffa"
        }
      ]
    }
  }

  @timetable_doc GeneratedGraphQL.bulk_create_upsert_timetable()
  @timetable_employee_doc GeneratedGraphQL.create_related_upsert_timetable_employee()

  @list_student_service_with_attendance_doc GeneratedGraphQL.list_student_service_with_attendance()
  @update_attendance_doc GeneratedGraphQL.update_related_student_attendance()

  describe "single attendance" do
    test "create attendance" do
      seed(@timetable_doc, @timetable_vars, test_actor())
      seed(@timetable_employee_doc, @first_timetable_employee_vars, test_actor())
      seed(@timetable_employee_doc, @second_timetable_employee_vars, test_actor())

      [head | _tail] = @timetable_vars.input.timetables

      filter_date = "2025-01-06"

      list_with_attendance_vars = %{
        timetable_id: head.id,
        filter_date: filter_date
      }

      list_with_attendance_data =
        Absinthe.data(
          @list_student_service_with_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: list_with_attendance_vars,
          actor: test_actor(),
          context: %{
            language: :km,
            timetable_id: head.id,
            filter_date: Date.from_iso8601!(filter_date)
          }
        )

      results = list_with_attendance_data.results

      vars_one = %{
        id: Enum.at(results, 0).attendance.id,
        input: %{
          id: Enum.at(results, 0).attendance.id,
          datetime: "2025-01-06T16:07:50Z",
          is_absent: true,
          late_time: 0,
          note: "អត់ចង់ជួបមុខគ្រូ",
          student_service_id: Enum.at(results, 0).attendance.student_service_id,
          timetable_id: Enum.at(results, 0).attendance.timetable_id,
          type: "ABSENT",
          draft_at: "2025-01-06T16:07:50Z",
          checked: false,
          attachments: []
        }
      }

      vars_two = %{
        id: Enum.at(results, 1).attendance.id,
        input: %{
          id: Enum.at(results, 1).attendance.id,
          datetime: "2025-01-06T16:07:50Z",
          is_absent: false,
          late_time: 10,
          note: "បែកកង់តាមផ្លូវ",
          student_service_id: Enum.at(results, 1).attendance.student_service_id,
          timetable_id: Enum.at(results, 1).attendance.timetable_id,
          type: "PRESENT_LATE",
          draft_at: "2025-01-06T16:07:50Z",
          checked: false,
          attachments: []
        }
      }

      vars_three = %{
        id: Enum.at(results, 2).attendance.id,
        input: %{
          id: Enum.at(results, 2).attendance.id,
          datetime: "2025-01-06T16:17:31Z",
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

      data_one =
        Absinthe.data(
          @update_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: vars_one,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(vars_one.id, data_one.result.id)
      assert_match([], data_one.errors)

      data_two =
        Absinthe.data(
          @update_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: vars_two,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(vars_two.id, data_two.result.id)
      assert_match([], data_two.errors)

      data_three =
        Absinthe.data(
          @update_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: vars_three,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(vars_three.id, data_three.result.id)
      assert_match([], data_three.errors)

      list_with_attendance_vars = %{
        timetable_id: head.id,
        filter_date: filter_date
      }

      list_with_attendance_data =
        Absinthe.data(
          @list_student_service_with_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: list_with_attendance_vars,
          actor: test_actor(),
          context: %{
            language: :km,
            timetable_id: head.id,
            filter_date: Date.from_iso8601!(filter_date)
          }
        )

      results = list_with_attendance_data.results
      assert_match(Map.drop(vars_one.input, [:attachments]), Enum.at(results, 0).attendance)
      assert_match(Map.drop(vars_two.input, [:attachments]), Enum.at(results, 1).attendance)
      assert_match(Map.drop(vars_three.input, [:attachments]), Enum.at(results, 2).attendance)
    end
  end
end
