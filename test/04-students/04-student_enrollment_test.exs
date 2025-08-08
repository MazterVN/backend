defmodule Test.StudentEnrollmentTest do
  use Sms.FeatureCase, async: true

  def create_enrollment_setting() do
    create_doc = GeneratedGraphQL.create_related_enrollment_setting()

    create_variables = %{
      input: %{
        id: Ash.UUID.generate(),
        name: "2019-2020 ទៅ 2020-2021",
        source_study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
        destination_study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
        seat_datetime_start: "2025-01-31T17:00:00Z",
        seat_datetime_end: "2025-02-28T16:59:59Z",
        enrollment_setting_sources: [
          %{
            id: "0f618615-7ee1-4038-a6c1-efe708488f90",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
            subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
            service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13"
          },
          %{
            id: "8815bd92-514a-466e-b4e5-21270b94837b",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
            subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
            service_detail_id: "461e99ba-38cf-4b37-bc15-17a143077363"
          },
          %{
            id: "92db34f9-4098-46bc-9452-14dd83c33652",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
            subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
            service_detail_id: "9994fe68-37da-48c5-9fae-273fe6bc0c06"
          }
        ],
        enrollment_setting_destinations: [
          %{
            id: "2906c08b-b7bd-40eb-9b08-8bcc4740b15f",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
            subject_grouping_id: "bcf98099-454b-4bb9-933c-c9bb9c267ac5",
            service_detail_id: "9850c21a-e606-4f12-a424-c0f8754a968f",
            building_room_id: "36e280d0-375a-47b0-95a4-990058b388c2",
            max_seat: 35
          },
          %{
            id: "87a5ef8a-5ae9-4f3a-86f3-4928fd5c4f24",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
            subject_grouping_id: "bcf98099-454b-4bb9-933c-c9bb9c267ac5",
            service_detail_id: "43035f26-db23-42a6-9eb6-9f5e79e09088",
            building_room_id: "faf7cd63-191d-4066-a950-49cb50b1b6cf",
            max_seat: 35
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
        context: %{language: :km}
      )

    assert_match(create_variables.input.id, create_data.result.id)
    assert_match([], create_data.errors)

    list_doc = GeneratedGraphQL.list_enrollment_settings()

    list_variables = %{
      datamanager: %{
        skip: 0,
        take: 35,
        search: [
          %{
            fields: [
              "name",
              "sourceStudyYear.nameLocalized",
              "destinationStudyYear.nameLocalized"
            ],
            operator: "CONTAINS",
            key: "2019-2020 ទៅ 2020-2021",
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
    assert_field_in_results(list_data.results, :name, create_variables.input.name)

    assert_field_in_results(
      list_data.results,
      "destination_study_year.name_localized",
      "២០២០-២០២១"
    )

    assert_field_in_results(
      list_data.results,
      "source_study_year.name_localized",
      "២០១៩-២០២០"
    )

    assert_field_in_results(
      list_data.results,
      :seat_datetime_start,
      create_variables.input.seat_datetime_start
    )

    assert_field_in_results(
      list_data.results,
      :seat_datetime_end,
      create_variables.input.seat_datetime_end
    )

    create_variables
  end

  # End of Create Enrollment Setting

  def edit_enrollment_setting(id) do
    doc = GeneratedGraphQL.edit_enrollment_setting()

    data =
      Absinthe.data(
        doc,
        SmsWeb.GraphqlSchema,
        variables: %{id: id},
        actor: test_actor(),
        context: %{language: :km}
      )

    assert_match(id, data.id)
  end

  def update_enrollment_setting(create_variables) do
    update_doc = GeneratedGraphQL.update_related_enrollment_setting()

    update_variables = %{
      id: create_variables.input.id,
      input: %{
        id: create_variables.input.id,
        name: create_variables.input.name <> " កែប្រែ",
        source_study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
        destination_study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
        seat_datetime_start: "2024-12-31T17:00:00Z",
        seat_datetime_end: "2025-01-31T16:59:59Z",
        enrollment_setting_sources: [
          %{
            id: "0f618615-7ee1-4038-a6c1-efe708488f90",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
            subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
            service_detail_id: "d30ce352-b637-4530-999a-ad4c70dd8f13"
          },
          %{
            id: "8815bd92-514a-466e-b4e5-21270b94837b",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6",
            subject_grouping_id: "fa96241b-4668-4683-b704-1e9dc098b5fb",
            service_detail_id: "1035a415-d574-4f70-9005-3e6682b5eb9e"
          }
        ],
        enrollment_setting_destinations: [
          %{
            id: "2906c08b-b7bd-40eb-9b08-8bcc4740b15f",
            study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
            subject_grouping_id: "bcf98099-454b-4bb9-933c-c9bb9c267ac5",
            service_detail_id: "8549ce78-70b7-4188-989b-367efbad967b",
            building_room_id: "36e280d0-375a-47b0-95a4-990058b388c2",
            max_seat: 40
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
    # End of Update

    list_doc = GeneratedGraphQL.list_enrollment_settings()

    list_variables = %{
      datamanager: %{
        skip: 0,
        take: 35,
        search: [
          %{
            fields: [
              "name",
              "sourceStudyYear.nameLocalized",
              "destinationStudyYear.nameLocalized"
            ],
            operator: "CONTAINS",
            key: "កែប្រែ",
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

    assert_field_in_results(list_data.results, :id, update_variables.input.id)

    assert_field_in_results(
      list_data.results,
      :name,
      create_variables.input.name <> " កែប្រែ"
    )

    assert_field_in_results(
      list_data.results,
      "destination_study_year.name_localized",
      "២០២០-២០២១"
    )

    assert_field_in_results(
      list_data.results,
      "source_study_year.name_localized",
      "២០១៩-២០២០"
    )

    assert_field_in_results(
      list_data.results,
      :seat_datetime_start,
      update_variables.input.seat_datetime_start
    )

    assert_field_in_results(
      list_data.results,
      :seat_datetime_end,
      update_variables.input.seat_datetime_end
    )

    update_variables
  end

  # End of Update Enrollment Setting

  def create_enrollment(
        enrollment_id,
        student_service_id,
        enrollment_student_draft_id,
        enrollment_current_address_draft_id,
        enrollment_parent_draft_id,
        enrollment_payment_attachment_id,
        update_enrollment_setting_variables
      ) do
    create_doc = GeneratedGraphQL.create_related_enrollment()
    list_doc = GeneratedGraphQL.list_enrollment()

    create_variables = %{
      input: %{
        id: enrollment_id,
        state: "PENDING",
        enrollment_setting_destination_id:
          hd(update_enrollment_setting_variables.input.enrollment_setting_destinations).id,
        building_room_seat_id: "3e4c9318-30b0-44b5-b330-93de538b4193",
        student_service_id: student_service_id,
        source_study_year_id: update_enrollment_setting_variables.input.source_study_year_id,
        destination_study_year_id:
          update_enrollment_setting_variables.input.destination_study_year_id,
        enrollment_student_drafts: [
          %{
            id: enrollment_student_draft_id,
            name: "Test",
            name_editable: false,
            latin: "Enrollment",
            latin_editable: false,
            dob: "2020-01-07",
            dob_editable: false,
            gender: "MALE",
            gender_editable: false,
            tel: "0123456789",
            tel_editable: false,
            email: "example@gmail.com",
            email_editable: true,
            facebook: "Pozz Lonely",
            facebook_editable: true,
            line_id: "pozzlonely",
            line_id_editable: true
          }
        ],
        enrollment_address_drafts: [
          %{
            id: enrollment_current_address_draft_id,
            type: "CURRENT",
            village_id: "d30f4afd-fa5e-4e64-ac83-76907426add5",
            village_id_editable: true
          },
          %{
            id: Ash.UUID.generate(),
            type: "POB",
            village_id: "cc11788c-2b9b-416b-8ca5-3cf7bb5fd63a",
            village_id_editable: true
          }
        ],
        enrollment_parent_drafts: [
          %{
            id: enrollment_parent_draft_id,
            name: "ស្រី ស្អាត",
            name_editable: true,
            latin: "Cute Girl",
            latin_editable: true,
            job: "SELLER",
            job_editable: true,
            tel: "0987654321",
            tel_editable: true,
            type: "MOTHER",
            type_editable: true
          },
          %{
            id: Ash.UUID.generate(),
            name: "ប្រុស សង្ហា",
            name_editable: true,
            latin: "Handsome Boy",
            latin_editable: true,
            job: "TEACHER",
            job_editable: true,
            tel: "0123456789",
            tel_editable: true,
            type: "FATHER",
            type_editable: true
          }
        ],
        enrollment_payment_attachments: [
          %{
            id: enrollment_payment_attachment_id,
            bucket: "pks-bucket-prod",
            key: "uploads/88bcdbb7-4e2c-4b89-bd2f-4e45a1ea4689-test-img.jpg",
            type: "OTHER",
            namespace: "ALL",
            note: "ABA KHQR"
          },
          %{
            id: Ash.UUID.generate(),
            bucket: "pks-bucket-prod",
            key: "uploads/f300a007-80ff-4922-9083-a6975da57311-Testing.docx",
            type: "OTHER",
            namespace: "ALL",
            note: "Cash on hand"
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
        context: %{language: :km}
      )

    assert_match(create_variables.input.id, create_data.result.id)
    assert_match([], create_data.errors)
    # End of Create Enrollment

    list_data =
      Absinthe.data(
        list_doc,
        SmsWeb.GraphqlSchema,
        variables:
          datamanager_config(
            [
              "studentService.student.name",
              "studentService.student.latin",
              "studentService.student.i18nGender.nameLocalized",
              "studentService.serviceName.nameLocalized",
              "enrollmentSettingDestination.serviceName.nameLocalized",
              "stateNameLocalized"
            ],
            "សម្រាប់តេស្ដចុះឈ្មោះ"
          ),
        actor: test_actor(),
        context: %{language: :km}
      )

    assert_field_in_results(
      list_data.results,
      "student_service.student.name",
      "សម្រាប់តេស្ដចុះឈ្មោះ"
    )

    assert_field_in_results(
      list_data.results,
      "student_service.student.latin",
      "Test Enrollment"
    )

    assert_field_in_results(
      list_data.results,
      "student_service.student.i18n_gender.name_localized",
      "ប្រុស"
    )

    assert_field_in_results(
      list_data.results,
      "student_service.service_name.name_localized",
      "11 ក"
    )

    assert_field_in_results(
      list_data.results,
      "enrollment_setting_destination.service_name.name_localized",
      "12 ក"
    )

    assert_field_in_results(
      list_data.results,
      "state_name_localized",
      "រង់ចាំ"
    )

    update_enrollment_setting_variables
  end

  # End of Create Enrollment
  def edit_enrollment(id) do
    doc = GeneratedGraphQL.edit_enrollment()

    data =
      Absinthe.data(
        doc,
        SmsWeb.GraphqlSchema,
        variables: %{id: id},
        actor: test_actor(),
        context: %{language: :km}
      )

    assert_match(id, data.id)
  end

  def update_enrollment(
        enrollment_id,
        student_service_id,
        enrollment_student_draft_id,
        enrollment_current_address_draft_id,
        enrollment_parent_draft_id,
        enrollment_payment_attachment_id,
        create_variables
      ) do
    update_doc = GeneratedGraphQL.update_related_enrollment()

    update_variables = %{
      id: enrollment_id,
      input: %{
        id: enrollment_id,
        state: "PROCESSED",
        enrollment_setting_destination_id:
          hd(create_variables.input.enrollment_setting_destinations).id,
        building_room_seat_id: "3e4c9318-30b0-44b5-b330-93de538b4193",
        student_service_id: student_service_id,
        source_study_year_id: create_variables.input.source_study_year_id,
        destination_study_year_id: create_variables.input.destination_study_year_id,
        enrollment_student_drafts: [
          %{
            id: enrollment_student_draft_id,
            name: "Test",
            name_editable: false,
            latin: "Enrollment",
            latin_editable: false,
            dob: "2020-01-07",
            dob_editable: false,
            gender: "MALE",
            gender_editable: false,
            tel: "0123456789",
            tel_editable: false,
            email: "example@gmail.comupdate",
            email_editable: true,
            facebook: "Pozz Lonely Update",
            facebook_editable: true,
            line_id: "pozzlonelyupdate",
            line_id_editable: true
          }
        ],
        enrollment_address_drafts: [
          %{
            id: enrollment_current_address_draft_id,
            type: "CURRENT",
            village_id: "6efdce61-6c37-476e-9256-6a649f1e4917",
            village_id_editable: true
          }
        ],
        enrollment_parent_drafts: [
          %{
            id: enrollment_parent_draft_id,
            name: "ស្រី ស្អាត",
            name_editable: true,
            latin: "Cute Girl",
            latin_editable: true,
            job: "SELLER",
            job_editable: true,
            tel: "0987654321",
            tel_editable: true,
            type: "MOTHER",
            type_editable: true
          }
        ],
        enrollment_payment_attachments: [
          %{
            id: enrollment_payment_attachment_id,
            bucket: "pks-bucket-prod",
            key: "uploads/6a7995bb-3148-40da-96d5-572129308db8-test-dog.jpeg",
            type: "OTHER",
            namespace: "ALL",
            note: "Due"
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

    assert_match(update_variables.input.id, update_data.result.id)
    assert_match([], update_data.errors)
  end

  describe "working with enrollment feature by Tester Role" do
    test "create current-study-year" do
      create_doc = GeneratedGraphQL.create_upsert_current_enrollment_study_year()

      id = Ash.UUID.generate()

      variables = %{
        input: %{
          id: id,
          source_study_year_id: "044f14f4-6c96-4730-a98e-9b6e177371df",
          destination_study_year_id: "ab32b758-e0e0-4cdd-b9ee-3245e9498874"
        }
      }

      create_data =
        Absinthe.data(
          create_doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match([], create_data.errors)
    end

    test "whole enrollment feature" do
      enrollment_id = Ash.UUID.generate()
      student_service_id = "603b5729-c496-44f1-861d-383648bcfe4e"
      enrollment_student_draft_id = Ash.UUID.generate()
      enrollment_current_address_draft_id = Ash.UUID.generate()
      enrollment_parent_draft_id = Ash.UUID.generate()
      enrollment_payment_attachment_id = Ash.UUID.generate()

      create_enrollment_setting_var = create_enrollment_setting()

      edit_enrollment_setting(create_enrollment_setting_var.input.id)

      update_enrollment_setting_var = update_enrollment_setting(create_enrollment_setting_var)

      create_enrollment_var =
        create_enrollment(
          enrollment_id,
          student_service_id,
          enrollment_student_draft_id,
          enrollment_current_address_draft_id,
          enrollment_parent_draft_id,
          enrollment_payment_attachment_id,
          update_enrollment_setting_var
        )

      edit_enrollment(enrollment_id)

      update_enrollment(
        enrollment_id,
        student_service_id,
        enrollment_student_draft_id,
        enrollment_current_address_draft_id,
        enrollment_parent_draft_id,
        enrollment_payment_attachment_id,
        create_enrollment_var
      )
    end
  end
end
