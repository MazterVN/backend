defmodule Test.StudentExportTest do
  use Sms.FeatureCase, async: true
  # alias Sms.Factory

  test "export-student-card66x97mm" do
    doc = GeneratedGraphQL.export_student_card66x97mm_data()

    variables = %{
      study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
      service_detail_ids: [
        "8549ce78-70b7-4188-989b-367efbad967b"
      ],
      student_ids: []
    }

    data =
      Absinthe.data(
        doc,
        SmsWeb.GraphqlSchema,
        variables: variables,
        actor: test_actor(),
        context: %{
          language: :km,
          study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
          service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"],
          student_ids: []
        }
      )

    assert_field_in_results(data.students, "name", "ណាក់ វណ្ណា")
    assert_field_in_results(data.students, "latin", "NAK VANNA")

    assert_field_in_results(
      data.students,
      "s3_profile_uri",
      "s3://pks-bucket-prod/placeholder.png"
    )

    assert_field_in_results(data.students, "dob", "1999-01-10")
    assert_field_in_results(data.students, "i18n_gender.name_km", "ប្រុស")

    first = data.students |> List.first()
    assert_field_in_results(first.fulltime_services, "service_name_km", "12 ក")
    [_, second | _] = data.students
    assert_field_in_results(second.additional_services, "service_name_km", "12 ក")
    assert_field_in_results(second.parents, "tel", "0921160080")
    assert_field_in_results(second.parents, "tel", "085885629")
  end

  test "export-student-card54x85mm" do
    doc = GeneratedGraphQL.export_student_card54x85mm_data()

    variables = %{
      study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
      service_detail_ids: [
        "8549ce78-70b7-4188-989b-367efbad967b"
      ],
      student_ids: []
    }

    data =
      Absinthe.data(
        doc,
        SmsWeb.GraphqlSchema,
        variables: variables,
        actor: test_actor(),
        context: %{
          language: :km,
          study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
          service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"],
          student_ids: []
        }
      )

    assert_field_in_results(data.students, "name", "ណាក់ វណ្ណា")
    assert_field_in_results(data.students, "latin", "NAK VANNA")

    assert_field_in_results(
      data.students,
      "s3_profile_uri",
      "s3://pks-bucket-prod/placeholder.png"
    )

    assert_field_in_results(data.students, "dob", "1999-01-10")
    assert_field_in_results(data.students, "i18n_gender.name_km", "ប្រុស")

    first = data.students |> List.first()
    assert_field_in_results(first.fulltime_services, "service_name_km", "12 ក")
    [_, second | _] = data.students
    assert_field_in_results(second.additional_services, "service_name_km", "12 ក")
    assert_field_in_results(second.parents, "tel", "0921160080")
    assert_field_in_results(second.parents, "tel", "085885629")
  end

  test "export-new-student-info" do
    doc = GeneratedGraphQL.export_new_student_info_data()

    variables = %{
      study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
      service_detail_ids: [
        "8549ce78-70b7-4188-989b-367efbad967b"
      ],
      student_ids: []
    }

    data =
      Absinthe.data(
        doc,
        SmsWeb.GraphqlSchema,
        variables: variables,
        actor: test_actor(),
        context: %{
          language: :km,
          study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
          service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"],
          student_ids: []
        }
      )

    assert_field_in_results(data.students, "name", "ណាក់ វណ្ណា")
    assert_field_in_results(data.students, "latin", "NAK VANNA")

    assert_field_in_results(
      data.students,
      "s3_profile_uri",
      "s3://pks-bucket-prod/placeholder.png"
    )

    assert_field_in_results(data.students, "dob", "1999-01-10")
    assert_field_in_results(data.students, "i18n_gender.name_km", "ប្រុស")

    assert_field_in_results(data.students, "current_address.village_name_km", "ស្ពានកណ្តោល")
    assert_field_in_results(data.students, "current_address.commune_name_km", "បវេល")
    assert_field_in_results(data.students, "current_address.district_name_km", "បវេល")
    assert_field_in_results(data.students, "current_address.province_name_km", "បាត់ដំបង")

    assert_field_in_results(data.students, "pob_address.village_name_km", "ស្វាយជ្រុំ")
    assert_field_in_results(data.students, "pob_address.commune_name_km", "សំរោង")
    assert_field_in_results(data.students, "pob_address.district_name_km", "សូទ្រនិគម")
    assert_field_in_results(data.students, "pob_address.province_name_km", "សៀមរាប")

    assert_field_in_results(data.students, "mother.name", "យិន ចាន់ធឿន")
    assert_field_in_results(data.students, "mother.tel", "085885629")
    assert_field_in_results(data.students, "mother.i18n_job.name_km", "លក់ដូរ")

    assert_field_in_results(data.students, "father.name", "តេស្ត")
    assert_field_in_results(data.students, "father.tel", "0921160080")
    assert_field_in_results(data.students, "father.i18n_job.name_km", "លក់ដូរ")

    first = data.students |> List.first()
    assert_field_in_results(first.fulltime_services, "service_name_km", "12 ក")
    [_, second | _] = data.students
    assert_field_in_results(second.additional_services, "service_name_km", "12 ក")
  end
end
