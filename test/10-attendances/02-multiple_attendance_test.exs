defmodule Test.MultipleAttendanceTest do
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

  @start_date "2025-01-06"
  @end_date "2025-01-12"

  @datetime "2025-01-06T09:27:51Z"
  @draft_at "2025-01-06T09:27:51Z"

  describe "multiple attendance" do
    test "create" do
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

      read_with_generate_doc = GeneratedGraphQL.read_student_attendance_with_generate()

      first_read_with_gen_vars = %{
        start_date: @start_date,
        end_date: @end_date,
        timetable_ids: [
          Enum.at(@morning_timetables, 0).id
        ],
        student_service_ids: [
          "14c577ef-5204-40c1-95ec-ca615d53efd1",
          "f08468f3-dd0a-4d91-90a1-c65e65c0cc06"
        ]
      }

      first_read_with_gen_data =
        Absinthe.data(
          read_with_generate_doc,
          SmsWeb.GraphqlSchema,
          variables: first_read_with_gen_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      batch_update_student_attendance_doc =
        GeneratedGraphQL.batch_update_related_student_attendance()

      # Without attachments
      first_batch_update_vars = %{
        input: %{
          student_attendances: [
            %{
              id: Enum.at(first_read_with_gen_data, 0).id,
              is_absent: false,
              late_time: 15,
              note: "ម៉ូតូខូច",
              student_service_id: "14c577ef-5204-40c1-95ec-ca615d53efd1",
              timetable_id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
              type: "PRESENT_LATE",
              attachments: [],
              checked: false,
              datetime: @datetime,
              draft_at: @draft_at
            },
            %{
              id: Enum.at(first_read_with_gen_data, 1).id,
              is_absent: false,
              late_time: 15,
              note: "ម៉ូតូខូច",
              student_service_id: "f08468f3-dd0a-4d91-90a1-c65e65c0cc06",
              timetable_id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
              type: "PRESENT_LATE",
              attachments: [],
              checked: false,
              datetime: @datetime,
              draft_at: @draft_at
            }
          ]
        }
      }

      first_data =
        Absinthe.data(
          batch_update_student_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: first_batch_update_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(true, first_data)

      second_read_with_gen_vars = %{
        start_date: @start_date,
        end_date: @end_date,
        timetable_ids: [
          Enum.at(@morning_timetables, 0).id
        ],
        student_service_ids: [
          "603b5729-c496-44f1-861d-383648bcfe4e"
        ]
      }

      second_read_with_gen_data =
        Absinthe.data(
          read_with_generate_doc,
          SmsWeb.GraphqlSchema,
          variables: second_read_with_gen_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      # With attachment
      second_batch_update_vars = %{
        input: %{
          student_attendances: [
            %{
              id: Enum.at(second_read_with_gen_data, 0).id,
              is_absent: true,
              late_time: 0,
              note: "មានជម្ងឺត្រូវទៅពេទ្យ",
              student_service_id: "603b5729-c496-44f1-861d-383648bcfe4e",
              timetable_id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
              type: "ABSENT",
              attachments: [
                %{
                  id: "6ecca2c3-9eab-4080-a1b4-713c02156c5b",
                  bucket: "pks-bucket-prod",
                  key: "uploads/10379155-b996-4788-9ea3-4bdbb615ef0d-Testing.docx",
                  note: "ខិលិតពេទ្យ"
                },
                %{
                  id: "65c14e6b-c130-401a-90a5-23070a9c45cf",
                  bucket: "pks-bucket-prod",
                  key: "uploads/b3d657ac-c129-4efb-979a-ecadcd4e11f8-Document.docx",
                  note: "វិក័យបត្រ"
                }
              ],
              checked: false,
              datetime: @datetime,
              draft_at: @draft_at
            }
          ]
        }
      }

      second_data =
        Absinthe.data(
          batch_update_student_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: second_batch_update_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(true, second_data)

      # With remove and update attachment
      third_batch_update_vars = %{
        input: %{
          student_attendances: [
            %{
              id: Enum.at(second_read_with_gen_data, 0).id,
              is_absent: true,
              late_time: 0,
              note: "មានជម្ងឺត្រូវទៅពេទ្យ",
              student_service_id: "603b5729-c496-44f1-861d-383648bcfe4e",
              timetable_id: "2ef0e0ca-bedd-4820-91f1-0f4da4cdfcf7",
              type: "ABSENT",
              checked: false,
              datetime: @datetime,
              draft_at: @datetime,
              attachments: [
                %{
                  id: "11a2fc0e-f3fb-49d3-af8a-4836182bf2b1",
                  bucket: "pks-bucket-prod",
                  key: "uploads/19597987-7630-45ac-9b7f-de5f8bf0e861-Take-notes.pdf",
                  note: "ខិលិតពេទ្យ កែប្រែ"
                }
              ]
            }
          ]
        }
      }

      third_data =
        Absinthe.data(
          batch_update_student_attendance_doc,
          SmsWeb.GraphqlSchema,
          variables: third_batch_update_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(true, third_data)

      # Verify Data

      list_with_attendance_vars = %{
        timetable_id: Enum.at(@morning_timetables, 0).id,
        filter_date: @start_date
      }

      list_with_attendance_data =
        Absinthe.data(
          GeneratedGraphQL.list_student_service_with_attendance_to_verify(),
          SmsWeb.GraphqlSchema,
          variables: list_with_attendance_vars,
          actor: test_actor(),
          context: %{
            language: :km,
            timetable_id: Enum.at(@morning_timetables, 0).id,
            filter_date: Date.from_iso8601!(@start_date)
          }
        )

      actuals =
        list_with_attendance_data.results
        |> Enum.sort_by(& &1.attendance.id)

      first_expect =
        first_batch_update_vars.input.student_attendances
        |> Enum.at(0)

      second_expect =
        first_batch_update_vars.input.student_attendances
        |> Enum.at(1)

      third_expect =
        third_batch_update_vars.input.student_attendances
        |> Enum.at(0)

      assert_match(
        first_expect,
        Enum.find(actuals, &(&1.attendance.id == first_expect.id)).attendance
      )

      assert_match(
        second_expect,
        Enum.find(actuals, &(&1.attendance.id == second_expect.id)).attendance
      )

      assert_match(
        third_expect,
        Enum.find(actuals, &(&1.attendance.id == third_expect.id)).attendance
      )
    end
  end
end
