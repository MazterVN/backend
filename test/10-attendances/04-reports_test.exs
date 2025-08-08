defmodule Test.AttendanceReportTest do
  use Sms.FeatureCase, async: true
  import Sms.Factory

  @subject_grouping_id "fa96241b-4668-4683-b704-1e9dc098b5fb"
  @service_detail_id "d30ce352-b637-4530-999a-ad4c70dd8f13"
  @subject_grouping_detail_id_1 "4893a2a7-c722-4d92-b15d-c9e1584b3411"
  @subject_grouping_detail_id_2 "1e8f7bd2-7c34-4523-8efd-d876e2a35240"

  # Days of week IDs mapped to make code more readable
  @days_of_week %{
    monday: "3a43062a-3a33-4719-a592-46aef4b68012",
    tuesday: "81da2cf1-eea9-44fa-b0a7-76f96c9ba09b",
    wednesday: "7fb13d75-ac90-406d-b460-d9a2a68fdfb6",
    thursday: "226b60db-6ff3-478a-ae40-da47f523f40a",
    friday: "39e296a5-faf7-4244-84e5-89868256e28e",
    saturday: "7728ee36-848b-4d2a-81be-cc497668ca7e",
    sunday: "8288c40e-c2d1-4207-b9b9-640a7de5756c"
  }

  @time_slots %{
    morning: %{start_time: "07:00:00", end_time: "08:45:00"},
    mid_day: %{start_time: "09:00:00", end_time: "10:45:00"}
  }

  # First time slot timetables (7:00-8:45)
  @morning_timetables [
                        %{
                          id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
                          days_of_week_id: @days_of_week.monday
                        },
                        %{
                          id: "62afa54f-74ce-4e59-bcad-f6501cf1ec76",
                          days_of_week_id: @days_of_week.tuesday
                        },
                        %{
                          id: "822cbe81-9fc7-4fa5-8b76-a1af8a12bcb2",
                          days_of_week_id: @days_of_week.wednesday
                        },
                        %{
                          id: "6b5473d4-8515-4bd8-af54-ea79f4171e68",
                          days_of_week_id: @days_of_week.thursday
                        },
                        %{
                          id: "5a270314-451d-41e2-9340-3008ca602895",
                          days_of_week_id: @days_of_week.friday
                        },
                        %{
                          id: "22521f9b-a186-468a-bf97-95f1b768eee9",
                          days_of_week_id: @days_of_week.saturday
                        },
                        %{
                          id: "ed3251c1-8b7b-4a83-b154-a540add63e2e",
                          days_of_week_id: @days_of_week.sunday
                        }
                      ]
                      |> Enum.map(fn timetable ->
                        Map.merge(timetable, @time_slots.morning)
                        |> Map.put(:subject_grouping_id, @subject_grouping_id)
                        |> Map.put(:subject_grouping_detail_id, @subject_grouping_detail_id_1)
                        |> Map.put(:service_detail_id, @service_detail_id)
                      end)

  # Second time slot timetables (9:00-10:45)
  @mid_day_timetables [
                        %{
                          id: "f60efedf-49ce-45dc-8aa3-3a712d70dffa",
                          days_of_week_id: @days_of_week.monday
                        },
                        %{
                          id: "c1185304-d930-4ba4-a340-1923a6faae2d",
                          days_of_week_id: @days_of_week.tuesday
                        },
                        %{
                          id: "ee7064b4-af33-4884-9d70-aed7d5e13f6b",
                          days_of_week_id: @days_of_week.wednesday
                        },
                        %{
                          id: "9ba7aed6-2b29-48fc-be3d-7d48fe9ebb0f",
                          days_of_week_id: @days_of_week.thursday
                        },
                        %{
                          id: "e45fce0f-838f-43e7-ad75-694a3b35df9e",
                          days_of_week_id: @days_of_week.friday
                        },
                        %{
                          id: "c931622a-401b-450c-9fcf-1293f689d695",
                          days_of_week_id: @days_of_week.saturday
                        },
                        %{
                          id: "1f96dd11-22ad-4662-8316-41f1c8a9ba81",
                          days_of_week_id: @days_of_week.sunday
                        }
                      ]
                      |> Enum.map(fn timetable ->
                        Map.merge(timetable, @time_slots.mid_day)
                        |> Map.put(:subject_grouping_id, @subject_grouping_id)
                        |> Map.put(:subject_grouping_detail_id, @subject_grouping_detail_id_2)
                        |> Map.put(:service_detail_id, @service_detail_id)
                      end)

  @timetable_vars %{
    input: %{
      subject_grouping_id: @subject_grouping_id,
      service_detail_id: @service_detail_id,
      timetables: @morning_timetables ++ @mid_day_timetables
    }
  }

  @first_timetable_employee_table_vars %{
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
  @second_timetable_employee_table_vars %{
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

  @create_timetable_doc GeneratedGraphQL.bulk_create_upsert_timetable()
  @create_timetable_employee_doc GeneratedGraphQL.create_related_upsert_timetable_employee()

  @list_student_service_with_attendance_doc GeneratedGraphQL.list_student_service_with_attendance()
  @update_attendance_doc GeneratedGraphQL.update_related_student_attendance()

  defp list_and_update(timetable_id, filter_date, data_config) do
    list_with_attendance_vars = %{
      timetable_id: timetable_id,
      filter_date: filter_date
    }

    %{results: results} =
      Absinthe.data(
        @list_student_service_with_attendance_doc,
        SmsWeb.GraphqlSchema,
        variables: list_with_attendance_vars,
        actor: test_actor(),
        context: %{
          language: :km,
          timetable_id: timetable_id,
          filter_date: Date.from_iso8601!(filter_date)
        }
      )

    Enum.with_index(results)
    |> Enum.map(fn {result, index} ->
      attendance_id = result.attendance.id
      student_service_id = result.attendance.student_service_id
      attendance_data = data_config.items |> Enum.at(index)

      update_attendance_vars = %{
        id: attendance_id,
        input:
          %{
            id: attendance_id,
            student_service_id: student_service_id
          }
          |> Map.merge(data_config.common)
          |> Map.merge(attendance_data)
      }

      seed(@update_attendance_doc, update_attendance_vars, test_actor())
    end)
  end

  defp verify_attendance(data) do
    result =
      Enum.reduce(data, %{count: %{}, late_time: 0}, fn item, acc ->
        # Count the type
        type_count = Map.update(acc.count, item.type, 1, &(&1 + 1))

        # Sum the lateTime
        total_late = acc.late_time + item.late_time

        %{count: type_count, late_time: total_late}
      end)

    %{
      attendance_absent: Map.get(result.count, "ABSENT") || 0,
      attendance_absent_excused: Map.get(result.count, "ABSENT_EXCUSED") || 0,
      attendance_late:
        case result.late_time do
          0 -> nil
          time -> "#{Map.get(result.count, "PRESENT_LATE")} time(s) #{time} minute(s)"
        end
    }
  end

  describe "report attendance" do
    test "verify" do
      seed(@create_timetable_doc, @timetable_vars, test_actor())

      seed(
        @create_timetable_employee_doc,
        @first_timetable_employee_table_vars,
        test_actor()
      )

      seed(
        @create_timetable_employee_doc,
        @second_timetable_employee_table_vars,
        test_actor()
      )

      data_config = %{
        monday: %{
          common: %{
            datetime: "2025-01-06T05:05:28Z",
            draft_at: "2025-01-06T05:05:28Z",
            note: nil,
            checked: false,
            attachments: [],
            timetable_id: hd(@morning_timetables).id
          },
          items: [
            %{
              type: "ABSENT",
              is_absent: true,
              late_time: 0
            },
            %{
              type: "PRESENT_LATE",
              is_absent: false,
              late_time: 15
            },
            %{
              type: "PRESENT_LATE",
              is_absent: false,
              late_time: 10
            }
          ]
        },
        tuesday: %{
          common: %{
            datetime: "2025-01-07T05:05:28Z",
            draft_at: "2025-01-07T05:05:28Z",
            note: nil,
            checked: false,
            attachments: [],
            timetable_id: Enum.at(@morning_timetables, 1).id
          },
          items: [
            %{
              type: "PRESENT",
              is_absent: false,
              late_time: 0
            },
            %{
              type: "ABSENT",
              is_absent: true,
              late_time: 0
            },
            %{
              type: "PRESENT_LATE",
              is_absent: false,
              late_time: 5
            }
          ]
        },
        wednesday: %{
          common: %{
            datetime: "2025-01-08T05:05:28Z",
            draft_at: "2025-01-08T05:05:28Z",
            note: nil,
            checked: false,
            attachments: [],
            timetable_id: Enum.at(@morning_timetables, 2).id
          },
          items: [
            %{
              type: "ABSENT",
              is_absent: false,
              late_time: 0
            },
            %{
              type: "ABSENT_EXCUSED",
              is_absent: true,
              late_time: 0
            },
            %{
              type: "PRESENT_LATE",
              is_absent: false,
              late_time: 12
            }
          ]
        }
      }

      list_and_update(Enum.at(@morning_timetables, 0).id, "2025-01-06", data_config.monday)
      list_and_update(Enum.at(@morning_timetables, 1).id, "2025-01-07", data_config.tuesday)
      list_and_update(Enum.at(@morning_timetables, 2).id, "2025-01-08", data_config.wednesday)

      report_doc = GeneratedGraphQL.list_student_service_with_attendance_report_test()

      vars = %{
        start_date: "2025-01-06",
        end_date: "2025-01-12",
        datamanager: %{
          skip: 0,
          take: 35,
          sorted: [
            %{
              name: "student.name",
              direction: "ASCENDING"
            },
            %{
              name: "serviceName.nameLocalized",
              direction: "ASCENDING"
            },
            %{
              name: "studyYear.value",
              direction: "DESCENDING"
            }
          ],
          where: [
            %{
              is_complex: false,
              field: "serviceDetailId",
              operator: "EQUAL",
              value: "d30ce352-b637-4530-999a-ad4c70dd8f13",
              ignore_case: false
            }
          ],
          requires_counts: true,
          search: []
        }
      }

      %{results: results} =
        Absinthe.data(
          report_doc,
          SmsWeb.GraphqlSchema,
          variables: vars,
          actor: test_actor(),
          context: %{
            language: :km
          }
        )

      first_attendance_expected =
        [
          Enum.at(data_config.monday.items, 0),
          Enum.at(data_config.tuesday.items, 0),
          Enum.at(data_config.wednesday.items, 0)
        ]
        |> verify_attendance()

      assert_match(
        first_attendance_expected,
        Enum.at(results, 0)
      )

      second_attendance_expected =
        [
          Enum.at(data_config.monday.items, 1),
          Enum.at(data_config.tuesday.items, 1),
          Enum.at(data_config.wednesday.items, 1)
        ]
        |> verify_attendance()

      assert_match(
        second_attendance_expected,
        Enum.at(results, 1)
      )

      third_attendance_expected =
        [
          Enum.at(data_config.monday.items, 2),
          Enum.at(data_config.tuesday.items, 2),
          Enum.at(data_config.wednesday.items, 2)
        ]
        |> verify_attendance()

      assert_match(
        third_attendance_expected,
        Enum.at(results, 2)
      )
    end
  end
end
