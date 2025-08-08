defmodule Test.FullGradeScoreAdnExportTest do
  use Sms.FeatureCase, async: true
  import Sms.Factory

  # Test data fixtures
  @create_template_vars %{
    input: %{
      id: "13a505a9-dc6c-466b-83d0-08979d73e354",
      name: "តេស្ដក្រុមពិន្ទុ",
      name_en: "Test score template",
      note: "For testing score template",
      subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
      grade_score_template_details: [
        %{
          id: "6a33742e-91be-4e10-beee-5beae4fe7c2e",
          months_of_year_id: "62f1d8c6-7eac-4f3a-b29d-d85a960fa05e",
          type: "SEMESTER",
          sort_order: 0
        },
        %{
          id: "bc6febf1-a2cd-4497-a6d2-c3b377b8c5b0",
          months_of_year_id: "2f2fa6b8-637b-4ae8-b578-b90afe078527",
          type: "MONTHLY",
          sort_order: 0
        },
        %{
          id: "349ec844-9e8c-4fca-94d6-aff36e167788",
          months_of_year_id: "3ce23b81-76b5-4255-acc4-73919a2b8af7",
          type: "MONTHLY",
          sort_order: 0
        },
        %{
          id: "a8718dd7-3b93-4939-8ec5-5bdf73e588ce",
          months_of_year_id: "4d37b251-db55-40f3-83e4-2caa22e1c77b",
          type: "MONTHLY",
          sort_order: 0
        }
      ]
    }
  }

  @update_template_vars %{
    id: "13a505a9-dc6c-466b-83d0-08979d73e354",
    input: %{
      id: "13a505a9-dc6c-466b-83d0-08979d73e354",
      name: "តេស្ដប្រចាំឆមាស",
      name_en: "Test semester",
      note: "For testing score template update",
      subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
      grade_score_template_details: [
        %{
          id: "6a33742e-91be-4e10-beee-5beae4fe7c2e",
          months_of_year_id: "7ec370df-e181-462e-9c89-c431800b67bf",
          type: "MONTHLY",
          sort_order: 0
        },
        %{
          id: "bc6febf1-a2cd-4497-a6d2-c3b377b8c5b0",
          months_of_year_id: "2f2fa6b8-637b-4ae8-b578-b90afe078527",
          type: "MONTHLY",
          sort_order: 0
        },
        %{
          id: "349ec844-9e8c-4fca-94d6-aff36e167788",
          months_of_year_id: "3ce23b81-76b5-4255-acc4-73919a2b8af7",
          type: "SEMESTER",
          sort_order: 0
        }
      ]
    }
  }

  # Common test constants
  @study_year_id "b1a7d0b6-8eb6-452a-932f-69e09e5338a6"
  @subject_grouping_id "fa96241b-4668-4683-b704-1e9dc098b5fb"
  @service_detail_id "d30ce352-b637-4530-999a-ad4c70dd8f13"
  @service_detail_ids [@service_detail_id]
  @service_detail_ids ["d30ce352-b637-4530-999a-ad4c70dd8f13"]
  @subject_grouping_detail_ids [
    "4893a2a7-c722-4d92-b15d-c9e1584b3411",
    "1e8f7bd2-7c34-4523-8efd-d876e2a35240"
  ]
  @january_month_id "7ec370df-e181-462e-9c89-c431800b67bf"
  @february_month_id "2f2fa6b8-637b-4ae8-b578-b90afe078527"
  @march_month_id "3ce23b81-76b5-4255-acc4-73919a2b8af7"

  describe "grade score template CRUD operations" do
    test "create" do
      create_doc = GeneratedGraphQL.create_related_grade_score_template()

      create_data =
        Absinthe.data(
          create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_template_vars,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@create_template_vars.input.id, create_data.result.id)
      assert_match([], create_data.errors)
    end

    test "list with search" do
      # Insert factory data first
      create_doc = GeneratedGraphQL.create_related_grade_score_template()
      seed(create_doc, @create_template_vars, test_actor())

      list_doc = Sms.GeneratedGraphQL.list_grade_score_template()

      variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          sorted: [
            %{
              name: "subjectGrouping.studyYear.value",
              direction: "DESCENDING"
            }
          ],
          search: [
            %{
              fields: [
                "subjectGrouping.studyYear.value",
                "name",
                "nameEn",
                "note"
              ],
              operator: "CONTAINS",
              key: "តេស្ដក្រុមពិន្ទុ",
              ignoreCase: true
            }
          ],
          requiresCounts: true,
          where: []
        }
      }

      list =
        Absinthe.data(
          list_doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      # Verify expected data in results
      assert_field_in_results(list.results, :id, @create_template_vars.input.id)
      assert_field_in_results(list.results, :name, @create_template_vars.input.name)
      assert_field_in_results(list.results, :name_en, @create_template_vars.input.name_en)
      assert_field_in_results(list.results, :note, @create_template_vars.input.note)

      assert_field_in_results(
        list.results,
        :subject_grouping_id,
        @create_template_vars.input.subject_grouping_id
      )

      assert_field_in_results(
        list.results,
        "subject_grouping.study_year.value",
        "២០១៩-២០២០"
      )
    end

    test "edit" do
      # Insert factory data first
      create_doc = GeneratedGraphQL.create_related_grade_score_template()
      data = seed(create_doc, @create_template_vars, test_actor())

      edit_doc = GeneratedGraphQL.edit_grade_score_template()

      edit =
        Absinthe.data(
          edit_doc,
          SmsWeb.GraphqlSchema,
          variables: %{id: data.result.id},
          actor: test_actor(),
          context: %{language: :km}
        )

      # Verify edit data matches input data
      assert_match(@create_template_vars.input.id, edit.id)
      assert_match(@create_template_vars.input.name, edit.name)
      assert_match(@create_template_vars.input.name_en, edit.name_en)
      assert_match(@create_template_vars.input.note, edit.note)
      assert_match(@create_template_vars.input.subject_grouping_id, edit.subject_grouping_id)

      # Verify template details
      list_struct = edit.grade_score_template_details
      list_map = @create_template_vars.input.grade_score_template_details
      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "update" do
      # Insert factory data first
      create_doc = GeneratedGraphQL.create_related_grade_score_template()
      data = seed(create_doc, @create_template_vars, test_actor())

      update_doc = GeneratedGraphQL.update_related_grade_score_template()

      update =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: @update_template_vars,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(data.result.id, update.result.id)
      assert_match([], update.errors)
    end
  end

  describe "export score monthly" do
    setup do
      # Prepare January scores for all export tests
      list_student_service_with_score_doc =
        GeneratedGraphQL.list_student_service_with_score_test()

      batch_update_grade_score_doc = GeneratedGraphQL.batch_update_grade_score()

      january_scores = [30, 38, 40, 42, 50, 44]

      january_student_data =
        get_student_data_for_month(@january_month_id, list_student_service_with_score_doc)

      update_scores_for_month(january_student_data, january_scores, batch_update_grade_score_doc)

      :ok
    end

    test "certificate" do
      doc = GeneratedGraphQL.score_monthly_certificate_data()

      params = %{
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      # Define expectations
      expect_year = %{name_en: "2019-2020", name_km: "២០១៩-២០២០"}
      expect_months_of_year = %{name_en: "January", name_km: "ខែមករា"}
      expect_student_service_count = 3
      expect_student_service_female_count = 0

      expect_monthly_certificate_rank_one = %{
        id: "603b5729-c496-44f1-861d-383648bcfe4e",
        student: %{
          id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          dob: "2010-02-02",
          latin: "Test Enrollment",
          i18n_gender: %{name_en: "Male", name_km: "ប្រុស"},
          s3_profile_uri:
            "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
        },
        grade_level_name_en: "A",
        grade_level_name_km: "ល្អប្រសើរ",
        service_name: %{en_value: "11 A", km_value: "11 ក"},
        new_gpa: 47.0,
        new_rank: 1,
        new_total_score: 94.0
      }

      # Verify certificate data
      assert_match(data.name_km, expect_year.name_km)
      assert_match(data.name_en, expect_year.name_en)
      assert_match(data.months_of_year.name_km, expect_months_of_year.name_km)
      assert_match(data.months_of_year.name_en, expect_months_of_year.name_en)
      assert_match(data.student_service_count, expect_student_service_count)

      assert_match(
        data.student_service_female_count,
        expect_student_service_female_count
      )

      # Find and verify top-ranked student
      actual_monthly_certificate_rank_one =
        data.student_services
        |> Enum.find(&(&1.new_rank == 1))

      assert_match(actual_monthly_certificate_rank_one, expect_monthly_certificate_rank_one)
    end

    test "transcript" do
      doc = GeneratedGraphQL.score_monthly_transcript_data()

      params = %{
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      # Define expectations
      expect_year = %{name_en: "2019-2020", name_km: "២០១៩-២០២០"}
      expect_months_of_year = %{name_en: "January", name_km: "ខែមករា"}
      expect_student_service_count = 3
      expect_student_service_female_count = 0

      expect_monthly_transcript_rank_one = %{
        id: "603b5729-c496-44f1-861d-383648bcfe4e",
        student: %{
          id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          dob: "2010-02-02",
          latin: "Test Enrollment",
          i18n_gender: %{name_en: "Male", name_km: "ប្រុស"},
          s3_profile_uri:
            "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
        },
        grade_level_name_en: "A",
        grade_level_name_km: "ល្អប្រសើរ",
        service_name: %{en_value: "11 A", km_value: "11 ក"},
        new_gpa: 47.0,
        new_rank: 1,
        new_total_score: 94.0,
        scores: [
          %{
            grade_level_name_en: "A",
            grade_level_name_km: "ល្អប្រសើរ",
            max_score: 50.0,
            rank: 1,
            score: 50.0,
            subject_grouping_detail: %{
              subject_name_en: "Mathematics ",
              subject_name_km: "គណិតវិទ្យា"
            }
          },
          %{
            grade_level_name_en: "B",
            grade_level_name_km: "ល្អណាស់",
            max_score: 50.0,
            rank: 1,
            score: 44.0,
            subject_grouping_detail: %{
              subject_name_en: "Khmer",
              subject_name_km: "ភាសាខ្មែរ"
            }
          }
        ]
      }

      # Verify transcript data
      assert_match(data.name_km, expect_year.name_km)
      assert_match(data.name_en, expect_year.name_en)
      assert_match(data.months_of_year.name_km, expect_months_of_year.name_km)
      assert_match(data.months_of_year.name_en, expect_months_of_year.name_en)
      assert_match(data.student_service_count, expect_student_service_count)

      assert_match(
        data.student_service_female_count,
        expect_student_service_female_count
      )

      # Find and verify top-ranked student with scores
      actual_monthly_transcript_rank_one =
        data.student_services
        |> Enum.find(&(&1.student.id == expect_monthly_transcript_rank_one.student.id))
        |> Map.update!(:scores, fn scores ->
          Enum.map(scores, &Map.drop(&1, [:id]))
        end)

      assert_match(expect_monthly_transcript_rank_one, actual_monthly_transcript_rank_one)
    end

    test "ranking table" do
      doc = GeneratedGraphQL.score_monthly_ranking_table_data()

      params = %{
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      # First service detail should be present
      data = hd(data.service_details)

      # Define expectations
      expect_service_name = %{name_localized: "11 ក"}
      expect_student_service_count = 3
      expect_student_service_female_count = 0
      expect_student_service_drop_out_count = 0
      expect_student_service_drop_out_female_count = 0
      expect_student_service_failed_gpa_count = 0
      expect_student_service_failed_gpa_female_count = 0
      expect_student_service_passed_gpa_count = 3
      expect_student_service_passed_gpa_female_count = 0

      expect_student_service_rank_one = %{
        id: "603b5729-c496-44f1-861d-383648bcfe4e",
        student: %{
          id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          latin: "Test Enrollment",
          i18n_gender: %{name_localized: "ប្រុស"}
        },
        grade_level_name: "ល្អប្រសើរ",
        service_name: %{name_localized: "11 ក"},
        new_gpa: 47.0,
        new_rank: 1,
        new_total_score: 94.0
      }

      # Find top-ranked student
      actual_student_service_rank_one =
        data.student_services
        |> Enum.find(&(&1.student.id == expect_student_service_rank_one.student.id))

      # Verify service stats
      assert_match(expect_service_name, data.service_name)
      assert_match(expect_student_service_count, data.student_service_count)

      assert_match(
        expect_student_service_female_count,
        data.student_service_female_count
      )

      assert_match(
        expect_student_service_drop_out_count,
        data.student_service_drop_out_count
      )

      assert_match(
        expect_student_service_drop_out_female_count,
        data.student_service_drop_out_female_count
      )

      assert_match(
        expect_student_service_failed_gpa_count,
        data.student_service_failed_gpa_count
      )

      assert_match(
        expect_student_service_failed_gpa_female_count,
        data.student_service_failed_gpa_female_count
      )

      assert_match(
        expect_student_service_passed_gpa_count,
        data.student_service_passed_gpa_count
      )

      assert_match(
        expect_student_service_passed_gpa_female_count,
        data.student_service_passed_gpa_female_count
      )

      # Verify top student
      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end

    test "check list" do
      doc = GeneratedGraphQL.score_monthly_check_list_data()

      params = %{
        subject_grouping_id: @subject_grouping_id,
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      expect_study_year = %{name_en: "2019-2020", name_km: "២០១៩-២០២០"}
      expect_months_of_year = %{name_en: "January", name_km: "ខែមករា"}

      assert_match(expect_months_of_year, data.months_of_year)
      assert_match(expect_study_year.name_en, data.name_en)
      assert_match(expect_study_year.name_km, data.name_km)

      # First service detail should be present
      data = hd(data.service_details)

      expect_service_name = %{name_en: "11 A", name_km: "11 ក"}

      assert_match(expect_service_name, data.service_name)

      expect_subject_grouping_details = [
        %{subject: %{name_en: "Khmer", name_km: "ភាសាខ្មែរ"}},
        %{
          subject: %{
            name_en: "Mathematics ",
            name_km: "គណិតវិទ្យា"
          }
        }
      ]

      actual_subject_grouping_details = data.subject_grouping_details

      assert_match(
        Enum.sort(expect_subject_grouping_details),
        Enum.sort(actual_subject_grouping_details)
      )

      expect_student_service_rank_one = %{
        student: %{
          id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          dob: "2010-02-02",
          latin: "Test Enrollment",
          i18n_gender: %{name_km: "ប្រុស"},
          s3_profile_uri:
            "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
        },
        grade_level_name_km: "ល្អប្រសើរ",
        scores: [%{score: 50.0}, %{score: 44.0}],
        new_gpa: 47.0,
        new_rank: 1,
        new_total_score: 94.0
      }

      actual_student_service_rank_one =
        data.student_services
        |> Enum.find(&(&1.student.id == expect_student_service_rank_one.student.id))

      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end

    test "check list template" do
      doc = GeneratedGraphQL.score_monthly_check_list_template_data()

      params = %{
        subject_grouping_id: @subject_grouping_id,
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      expect_study_year = %{name_en: "2019-2020", name_km: "២០១៩-២០២០"}
      expect_months_of_year = %{name_en: "January", name_km: "ខែមករា"}

      assert_match(expect_months_of_year, data.months_of_year)
      assert_match(expect_study_year.name_en, data.name_en)
      assert_match(expect_study_year.name_km, data.name_km)

      # First service detail should be present
      data = hd(data.service_details)

      expect_service_name = %{name_en: "11 A", name_km: "11 ក"}

      assert_match(expect_service_name, data.service_name)

      expect_subject_grouping_details = [
        %{subject: %{name_en: "Khmer", name_km: "ភាសាខ្មែរ"}},
        %{
          subject: %{
            name_en: "Mathematics ",
            name_km: "គណិតវិទ្យា"
          }
        }
      ]

      actual_subject_grouping_details = data.subject_grouping_details

      assert_match(
        Enum.sort(expect_subject_grouping_details),
        Enum.sort(actual_subject_grouping_details)
      )

      expect_student = %{
        id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
        name: "សម្រាប់តេស្ដចុះឈ្មោះ",
        dob: "2010-02-02",
        latin: "Test Enrollment",
        i18n_gender: %{name_km: "ប្រុស"},
        s3_profile_uri:
          "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
      }

      actault_student =
        data.student_services
        |> Enum.find(&(&1.student.id == expect_student.id))
        |> Map.get(:student)

      assert_match(expect_student, actault_student)
    end

    test "honor list" do
      doc = GeneratedGraphQL.score_monthly_honor_list_data()

      params = %{
        subject_grouping_id: @subject_grouping_id,
        study_year_id: @study_year_id,
        service_detail_ids: @service_detail_ids,
        months_of_year_id: @january_month_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: params,
          actor: test_actor(),
          context: %{
            language: :km,
            months_of_year_id: params.months_of_year_id,
            study_year_id: params.study_year_id,
            service_detail_ids: params.service_detail_ids
          }
        )

      expect_study_year = %{name_en: "2019-2020", name_km: "២០១៩-២០២០"}
      expect_months_of_year = %{name_en: "January", name_km: "ខែមករា"}

      assert_match(expect_months_of_year, data.months_of_year)
      assert_match(expect_study_year.name_en, data.name_en)
      assert_match(expect_study_year.name_km, data.name_km)

      # First service detail should be present
      data = hd(data.service_details)

      expect_service_name = %{name_en: "11 A", name_km: "11 ក"}

      assert_match(expect_service_name, data.service_name)

      expect_student_service_rank_one = %{
        student: %{
          id: "4c5d4579-a7b8-4fb2-8b8b-a09151515bbf",
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          latin: "Test Enrollment",
          s3_profile_uri:
            "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
        },
        new_rank: 1,
        new_total_score: 94.0
      }

      actault_student_service_rank_one =
        data.student_services
        |> Enum.find(&(&1.student.id == expect_student_service_rank_one.student.id))

      assert_match(expect_student_service_rank_one, actault_student_service_rank_one)
    end
  end

  describe "export score semester" do
    setup do
      # Insert factory data first
      create_doc = GeneratedGraphQL.create_related_grade_score_template()
      seed(create_doc, @update_template_vars, test_actor())

      # Common GraphQL docs
      list_student_service_with_score_doc =
        GeneratedGraphQL.list_student_service_with_score_test()

      batch_update_grade_score_doc = GeneratedGraphQL.batch_update_grade_score()

      # Record and verify January scores
      january_scores = [30, 38, 40, 42, 50, 44]

      january_student_data =
        get_student_data_for_month(@january_month_id, list_student_service_with_score_doc)

      january_update_result =
        update_scores_for_month(
          january_student_data,
          january_scores,
          batch_update_grade_score_doc
        )

      assert_successful_score_update(january_update_result)

      # Record and verify February scores
      february_scores = [47, 50, 45, 39, 46, 40]

      february_student_data =
        get_student_data_for_month(@february_month_id, list_student_service_with_score_doc)

      february_update_result =
        update_scores_for_month(
          february_student_data,
          february_scores,
          batch_update_grade_score_doc
        )

      assert_successful_score_update(february_update_result)

      # Record and verify March scores
      march_scores = [37, 45, 30, 39, 49, 50]

      march_student_data =
        get_student_data_for_month(@march_month_id, list_student_service_with_score_doc)

      march_update_result =
        update_scores_for_month(
          march_student_data,
          march_scores,
          batch_update_grade_score_doc
        )

      assert_successful_score_update(march_update_result)

      :ok
    end

    test "list" do
      doc = GeneratedGraphQL.score_semester_list_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        student_service_count: 3,
        student_service_female_count: 0,
        is_annual: false,
        student_service_drop_out_count: 0,
        student_service_drop_out_female_count: 0,
        student_service_failed_gpa_count: 0,
        student_service_failed_gpa_female_count: 0,
        student_service_passed_gpa_count: 3,
        student_service_passed_gpa_female_count: 0,
        study_year_name_km: "២០១៩-២០២០",
        monthly_headers: [
          %{months_of_year_name_km: "ខែកុម្ភៈ"},
          %{months_of_year_name_km: "ខែមករា"}
        ],
        service_detail: %{service_name_km: "11 ក"},
        subject_headers: [
          %{subject_name_km: "គណិតវិទ្យា"},
          %{subject_name_km: "ភាសាខ្មែរ"}
        ]
      }

      assert_match(expect.name, data.name)
      assert_match(expect.student_service_count, data.student_service_count)
      assert_match(expect.student_service_female_count, data.student_service_female_count)
      assert_match(expect.is_annual, data.is_annual)
      assert_match(expect.student_service_drop_out_count, data.student_service_drop_out_count)

      assert_match(
        expect.student_service_drop_out_female_count,
        data.student_service_drop_out_female_count
      )

      assert_match(expect.student_service_failed_gpa_count, data.student_service_failed_gpa_count)

      assert_match(
        expect.student_service_failed_gpa_female_count,
        data.student_service_failed_gpa_female_count
      )

      assert_match(expect.student_service_passed_gpa_count, data.student_service_passed_gpa_count)

      assert_match(
        expect.student_service_passed_gpa_female_count,
        data.student_service_passed_gpa_female_count
      )

      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.monthly_headers, data.monthly_headers)
      assert_match(expect.service_detail, data.service_detail)
      assert_match(expect.subject_headers, data.subject_headers)

      expect_rank_one_student_service = %{
        id: "603b5729-c496-44f1-861d-383648bcfe4e",
        semester_grade_scores: [%{rank: 1, score: 49.0}, %{rank: 1, score: 50.0}],
        student: %{
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          i18n_gender: %{name_km: "ប្រុស"}
        },
        annual_avg_gpa: 47.25,
        annual_grade_level_name: "ល្អប្រសើរ",
        annual_rank: 1,
        monthly_avg_gpa: 45.0,
        monthly_rank: 1,
        monthly_student_service_score_template_details: [
          %{gpa: 47.0},
          %{gpa: 43.0}
        ],
        semester_gpa: 49.5,
        semester_rank: 1,
        total_semester_score: 99.0
      }

      actual_rank_one_student_service =
        data.student_services |> Enum.find(&(&1.semester_rank == 1))

      assert_match(expect_rank_one_student_service, actual_rank_one_student_service)
    end

    test "list summary" do
      doc = GeneratedGraphQL.score_semester_list_summary_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id,
        format: "PDF"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        student_service_count: 3,
        student_service_female_count: 0,
        is_annual: false,
        student_service_drop_out_count: 0,
        student_service_drop_out_female_count: 0,
        student_service_failed_gpa_count: 0,
        student_service_failed_gpa_female_count: 0,
        student_service_passed_gpa_count: 3,
        student_service_passed_gpa_female_count: 0,
        study_year_name_km: "២០១៩-២០២០",
        service_detail: %{service_name_km: "11 ក"}
      }

      assert_match(expect.name, data.name)
      assert_match(expect.student_service_count, data.student_service_count)
      assert_match(expect.student_service_female_count, data.student_service_female_count)
      assert_match(expect.is_annual, data.is_annual)
      assert_match(expect.student_service_drop_out_count, data.student_service_drop_out_count)

      assert_match(
        expect.student_service_drop_out_female_count,
        data.student_service_drop_out_female_count
      )

      assert_match(expect.student_service_failed_gpa_count, data.student_service_failed_gpa_count)

      assert_match(
        expect.student_service_failed_gpa_female_count,
        data.student_service_failed_gpa_female_count
      )

      assert_match(expect.student_service_passed_gpa_count, data.student_service_passed_gpa_count)

      assert_match(
        expect.student_service_passed_gpa_female_count,
        data.student_service_passed_gpa_female_count
      )

      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.service_detail, data.service_detail)

      expect_student_service_rank_one = %{
        id: "603b5729-c496-44f1-861d-383648bcfe4e",
        student: %{
          name: "សម្រាប់តេស្ដចុះឈ្មោះ",
          i18n_gender: %{name_km: "ប្រុស"}
        },
        annual_avg_gpa: 47.25,
        annual_grade_level_name: "ល្អប្រសើរ",
        annual_rank: 1,
        monthly_avg_gpa: 45.0,
        semester_gpa: 49.5
      }

      actualt_student_service_rank_one =
        data.student_services |> Enum.find(&(&1.annual_rank == 1))

      assert_match(expect_student_service_rank_one, actualt_student_service_rank_one)
    end

    test "certificate" do
      doc = GeneratedGraphQL.score_semester_certificate_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        name_en: "Test semester",
        student_service_count: 3,
        student_service_female_count: 0,
        study_year_name_en: "2019-2020",
        study_year_name_km: "២០១៩-២០២០",
        service_detail: %{service_name_en: "11 A", service_name_km: "11 ក"}
      }

      assert_match(expect.name, data.name)
      assert_match(expect.name_en, data.name_en)
      assert_match(expect.student_service_count, data.student_service_count)
      assert_match(expect.student_service_female_count, data.student_service_female_count)
      assert_match(expect.study_year_name_en, data.study_year_name_en)
      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.service_detail, data.service_detail)

      expect_student_service_rank_one =
        %{
          id: "603b5729-c496-44f1-861d-383648bcfe4e",
          student: %{
            name: "សម្រាប់តេស្ដចុះឈ្មោះ",
            dob: "2010-02-02",
            latin: "Test Enrollment",
            i18n_gender: %{name_en: "Male", name_km: "ប្រុស"},
            s3_profile_uri:
              "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
          },
          annual_avg_gpa: 47.25,
          annual_grade_level_name_en: "A",
          annual_grade_level_name_km: "ល្អប្រសើរ",
          annual_rank: 1
        }

      actual_student_service_rank_one = data.student_services |> Enum.find(&(&1.annual_rank == 1))
      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end

    test "certificate formal" do
      doc = GeneratedGraphQL.score_semester_certificate_formal_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        name_en: "Test semester",
        student_service_count: 3,
        student_service_female_count: 0,
        study_year_name_en: "2019-2020",
        study_year_name_km: "២០១៩-២០២០",
        service_detail: %{service_name_en: "11 A", service_name_km: "11 ក"}
      }

      assert_match(expect.name, data.name)
      assert_match(expect.name_en, data.name_en)
      assert_match(expect.student_service_count, data.student_service_count)
      assert_match(expect.student_service_female_count, data.student_service_female_count)
      assert_match(expect.study_year_name_en, data.study_year_name_en)
      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.service_detail, data.service_detail)

      expect_student_service_rank_one =
        %{
          id: "603b5729-c496-44f1-861d-383648bcfe4e",
          student: %{
            name: "សម្រាប់តេស្ដចុះឈ្មោះ",
            dob: "2010-02-02",
            latin: "Test Enrollment",
            i18n_gender: %{name_en: "Male", name_km: "ប្រុស"},
            s3_profile_uri:
              "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
          },
          annual_avg_gpa: 47.25,
          annual_grade_level_name_en: "A",
          annual_grade_level_name_km: "ល្អប្រសើរ",
          annual_rank: 1
        }

      actual_student_service_rank_one = data.student_services |> Enum.find(&(&1.annual_rank == 1))

      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end

    test "transcript" do
      doc = GeneratedGraphQL.score_semester_transcript_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        name_en: "Test semester",
        service_detail: %{service_name_en: "11 A", service_name_km: "11 ក"},
        is_annual: false,
        study_year_name_km: "២០១៩-២០២០",
        study_year_name_en: "2019-2020",
        student_service_count: 3,
        student_service_female_count: 0
      }

      assert_match(expect.name, data.name)
      assert_match(expect.name_en, data.name_en)
      assert_match(expect.service_detail, data.service_detail)
      assert_match(expect.is_annual, data.is_annual)
      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.study_year_name_en, data.study_year_name_en)
      assert_match(expect.student_service_count, data.student_service_count)
      assert_match(expect.student_service_female_count, data.student_service_female_count)

      expect_student_service_rank_one =
        %{
          id: "603b5729-c496-44f1-861d-383648bcfe4e",
          student: %{
            name: "សម្រាប់តេស្ដចុះឈ្មោះ",
            dob: "2010-02-02",
            latin: "Test Enrollment",
            i18n_gender: %{name_en: "Male", name_km: "ប្រុស"},
            s3_profile_uri:
              "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
          },
          annual_avg_gpa: 47.25,
          annual_grade_level_name_en: "A",
          annual_grade_level_name_km: "ល្អប្រសើរ",
          annual_rank: 1,
          monthly_avg_gpa: 45.0,
          semester_gpa: 49.5
        }

      actual_student_service_rank_one = data.student_services |> Enum.find(&(&1.annual_rank == 1))

      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end

    test "honor list" do
      doc = GeneratedGraphQL.score_semester_honor_list_data()

      query_params = %{
        grade_score_template_id: @create_template_vars.input.id,
        service_detail_id: @service_detail_id,
        subject_grouping_id: @subject_grouping_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: query_params,
          actor: test_actor(),
          context: %{
            language: :km,
            grade_score_template_id: @create_template_vars.input.id,
            service_detail_id: @service_detail_id,
            subject_grouping_id: @subject_grouping_id
          }
        )

      expect = %{
        name: "តេស្ដប្រចាំឆមាស",
        name_en: "Test semester",
        study_year_name_en: "2019-2020",
        study_year_name_km: "២០១៩-២០២០",
        service_detail: %{service_name_en: "11 A", service_name_km: "11 ក"}
      }

      assert_match(expect.name, data.name)
      assert_match(expect.name_en, data.name_en)
      assert_match(expect.study_year_name_en, data.study_year_name_en)
      assert_match(expect.study_year_name_km, data.study_year_name_km)
      assert_match(expect.service_detail, data.service_detail)

      expect_student_service_rank_one =
        %{
          id: "603b5729-c496-44f1-861d-383648bcfe4e",
          student: %{
            name: "សម្រាប់តេស្ដចុះឈ្មោះ",
            dob: "2010-02-02",
            latin: "Test Enrollment",
            s3_profile_uri:
              "s3://pks-bucket-prod/uploads/60bf4f34-b474-4140-824c-cf6a915a847a-logo.png"
          },
          annual_rank: 1
        }

      actual_student_service_rank_one = data.student_services |> Enum.find(&(&1.annual_rank == 1))

      assert_match(expect_student_service_rank_one, actual_student_service_rank_one)
    end
  end

  # Helper functions

  defp get_student_data_for_month(month_id, doc) do
    query_params = %{
      subject_grouping_id: @subject_grouping_id,
      service_detail_ids: @service_detail_ids,
      subject_grouping_detail_ids: @subject_grouping_detail_ids,
      months_of_year_id: month_id
    }

    Absinthe.data(
      doc,
      SmsWeb.GraphqlSchema,
      variables: query_params,
      actor: test_actor(),
      context: %{
        language: :km,
        months_of_year_id: query_params.months_of_year_id,
        study_year_id: @study_year_id,
        service_detail_ids: query_params.service_detail_ids
      }
    )
  end

  defp update_scores_for_month(student_data, scores, doc) do
    grade_scores = transform_score_from_list(student_data.results, scores)

    update_params = %{
      id: hd(grade_scores).id,
      input: %{grade_scores: grade_scores}
    }

    Absinthe.data(
      doc,
      SmsWeb.GraphqlSchema,
      variables: update_params,
      actor: test_actor(),
      context: %{
        language: :km
      }
    )
  end

  defp assert_successful_score_update(update_result) do
    assert_match(update_result.result.id, update_result.result.id)
    assert_match([], update_result.errors)
  end
end
