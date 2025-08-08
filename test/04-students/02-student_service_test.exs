defmodule Test.Settings.Grades.StudentServiceTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @study_year_doc GeneratedGraphQL.create_related_study_year()
  @study_year_id Ash.UUID.generate()
  @begins_at "1999-01-01"
  @ends_at "2000-12-31"
  @study_year_km "១៩៩៩-២០០០"
  @study_year_en "1999-2000"
  @study_year_variables %{
    input: %{
      id: @study_year_id,
      name: "Master Record",
      language: "KM",
      begins_at: @begins_at,
      ends_at: @ends_at,
      study_years: [
        %{
          id: Ash.UUID.generate(),
          name: @study_year_km,
          language: "KM",
          begins_at: @begins_at,
          ends_at: @ends_at
        },
        %{
          id: Ash.UUID.generate(),
          name: @study_year_en,
          language: "EN",
          begins_at: @begins_at,
          ends_at: @ends_at
        }
      ]
    }
  }

  @student_doc GeneratedGraphQL.create_related_student()

  @student_id Ash.UUID.generate()
  @student_name "តេស្ដ សិស្ស"
  @student_latin "Test Student"
  @student_gender "MALE"
  @student_dob "2020-01-01"
  @student_tel "0123456789"
  @student_variables %{
    input: %{
      id: @student_id,
      book_id: "00000",
      name: @student_name,
      latin: @student_latin,
      gender: @student_gender,
      dob: @student_dob,
      tel: @student_tel,
      contacts: [
        %{
          id: Ash.UUID.generate(),
          type: "TEL",
          value: "0123456789"
        },
        %{
          id: Ash.UUID.generate(),
          type: "TELEGRAM",
          value: "0123456789"
        }
      ],
      student_relatives: [],
      student_parents: [],
      student_addresses: [],
      student_images: []
    }
  }

  @service_type_doc GeneratedGraphQL.create_related_service_type()

  @service_type_id Ash.UUID.generate()
  @service_type_km "ប្រភេទសេវាកម្ម"
  @service_type_en "Service type"
  @service_type_variables %{
    input: %{
      id: @service_type_id,
      name: "Master Record",
      language: "KM",
      service_types: [
        %{
          id: Ash.UUID.generate(),
          name: @service_type_km,
          language: "KM"
        },
        %{
          id: Ash.UUID.generate(),
          name: @service_type_en,
          language: "EN"
        }
      ]
    }
  }

  @service_name_doc GeneratedGraphQL.create_related_service_name()
  @service_name_id_1 Ash.UUID.generate()
  @service_name_id_2 Ash.UUID.generate()
  @service_name_id_3 Ash.UUID.generate()
  @service_name_id_4 Ash.UUID.generate()
  @service_name_variables [
    %{
      input: %{
        id: @service_name_id_1,
        name: "Master Record",
        language: "KM",
        service_names: [
          %{
            id: Ash.UUID.generate(),
            name: "13 ក",
            language: "KM"
          },
          %{
            id: Ash.UUID.generate(),
            name: "13 A",
            language: "EN"
          }
        ]
      }
    },
    %{
      input: %{
        id: @service_name_id_2,
        name: "Master Record",
        language: "KM",
        service_names: [
          %{
            id: Ash.UUID.generate(),
            name: "13 ខ",
            language: "KM"
          },
          %{
            id: Ash.UUID.generate(),
            name: "13 B",
            language: "EN"
          }
        ]
      }
    },
    %{
      input: %{
        id: @service_name_id_3,
        name: "Master Record",
        language: "KM",
        service_names: [
          %{
            id: Ash.UUID.generate(),
            name: "13 គ",
            language: "KM"
          },
          %{
            id: Ash.UUID.generate(),
            name: "13 C",
            language: "EN"
          }
        ]
      }
    },
    %{
      input: %{
        id: @service_name_id_4,
        name: "Master Record",
        language: "KM",
        service_names: [
          %{
            id: Ash.UUID.generate(),
            name: "13 ឃ",
            language: "KM"
          },
          %{
            id: Ash.UUID.generate(),
            name: "13 D",
            language: "EN"
          }
        ]
      }
    }
  ]

  @service_doc GeneratedGraphQL.create_related_upsert_service()
  @service_detail_id_1 Ash.UUID.generate()
  @service_detail_id_2 Ash.UUID.generate()
  @service_detail_id_3 Ash.UUID.generate()
  @service_fee_id_1 Ash.UUID.generate()
  @service_fee_id_2 Ash.UUID.generate()
  @service_fee_id_3 Ash.UUID.generate()
  @service_fee_id_4 Ash.UUID.generate()
  @service_variables %{
    input: %{
      id: Ash.UUID.generate(),
      name: "តេស្ដ សេវាកម្ម",
      description: "Test Service",
      begins_at: @begins_at,
      ends_at: @ends_at,
      study_year_id: @study_year_id,
      type: "TRANSPORT",
      service_details: [
        %{
          id: @service_detail_id_1,
          service_name_id: @service_name_id_1
        },
        %{
          id: @service_detail_id_2,
          service_name_id: @service_name_id_2
        },
        %{
          id: @service_detail_id_3,
          service_name_id: @service_name_id_3
        }
      ],
      service_fees: [
        %{
          id: @service_fee_id_1,
          month_repeat: 1,
          price: 1,
          fixed_discount: 1
        },
        %{
          id: @service_fee_id_2,
          month_repeat: 3,
          price: 3,
          fixed_discount: 3
        },
        %{
          id: @service_fee_id_3,
          month_repeat: 6,
          price: 6,
          fixed_discount: 6
        },
        %{
          id: @service_fee_id_4,
          month_repeat: 12,
          price: 12,
          fixed_discount: 12
        }
      ]
    }
  }

  @create_doc GeneratedGraphQL.create_upsert_student_service()
  @id Ash.UUID.generate()
  @create_variables %{
    input: %{
      id: @id,
      is_active: true,
      student_id: @student_id,
      study_year_id: @study_year_id,
      service_detail_id: @service_detail_id_1,
      service_type_id: @service_type_id,
      shift_type: "FULLTIME",
      note: "Service Note Test"
    }
  }
  setup do
    Factory.seed(@student_doc, @student_variables, test_actor())

    Factory.seed(@study_year_doc, @study_year_variables, test_actor())

    Enum.map(@service_name_variables, &Factory.seed(@service_name_doc, &1, test_actor()))

    Factory.seed(@service_doc, @service_variables, test_actor())

    Factory.seed(@service_type_doc, @service_type_variables, test_actor())

    :ok
  end

  describe "working with student-service" do
    test "create" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(@create_variables.input.id, data.result.id)
      assert_match(@create_variables.input.is_active, data.result.is_active)
      assert_match(@create_variables.input.student_id, data.result.student_id)
      assert_match(@create_variables.input.study_year_id, data.result.study_year_id)
      assert_match(@create_variables.input.service_detail_id, data.result.service_detail_id)
      assert_match(@create_variables.input.service_type_id, data.result.service_type_id)
      assert_match(@create_variables.input.shift_type, data.result.shift_type)
      assert_match(@create_variables.input.note, data.result.note)
    end

    test "list with search" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_student_services()

      variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          sorted: [
            %{name: "student.name", direction: "ASCENDING"},
            %{name: "study_year_localized.name", direction: "DESCENDING"}
          ],
          where: [
            %{
              is_complex: false,
              field: "is_active",
              operator: "EQUAL",
              value: true,
              ignore_case: false
            }
          ],
          search: [
            %{
              fields: [
                "study_year_localized.name",
                "service_name.name_localized",
                "service_type_localized.name",
                "student.name",
                "student.latin",
                "student.localized_gender",
                "student.tel"
              ],
              operator: "CONTAINS",
              key: @study_year_km,
              ignore_case: true
            }
          ],
          requires_counts: true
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

      assert_field_in_results(data.results, "student.name", @student_name)
      assert_field_in_results(data.results, "student.latin", @student_latin)
      assert_field_in_results(data.results, "student.tel", @student_tel)
      assert_field_in_results(data.results, "student.dob", @student_dob)
    end

    # test "update" do
    #   doc = GeneratedGraphQL.create_upsert_student_service()

    #   variables = %{
    #     input: %{
    #       id: "ae0d402d-6d23-427f-9885-a9a0fb1cce78",
    #       is_active: false,
    #       student_id: "1c91950f-234c-40c5-93d7-e074c4c1627e",
    #       study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
    #       service_detail_id: "8549ce78-70b7-4188-989b-367efbad967b",
    #       service_type_id: "adabde7a-bb6c-42f4-838e-871067cacea8",
    #       shift_type: "OTHER",
    #       note: "Note Update"
    #     }
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_match(variables.input.id, data.result.id)
    #   assert_match(variables.input.is_active, data.result.is_active)
    #   assert_match(variables.input.student_id, data.result.student_id)
    #   assert_match(variables.input.study_year_id, data.result.study_year_id)
    #   assert_match(variables.input.service_detail_id, data.result.service_detail_id)
    #   assert_match(variables.input.service_type_id, data.result.service_type_id)
    #   assert_match(variables.input.shift_type, data.result.shift_type)
    #   assert_match(variables.input.note, data.result.note)
    # end

    # test "create + list + update student-service-log" do
    #   create_doc = GeneratedGraphQL.create_related_upsert_student_service_log()

    #   id = Ash.UUID.generate()

    #   create_variables = %{
    #     input: %{
    #       id: id,
    #       date: "2025-02-01",
    #       type: "DROP",
    #       student_service_id: "ae0d402d-6d23-427f-9885-a9a0fb1cce78",
    #       reasons: [
    #         %{
    #           id: Ash.UUID.generate(),
    #           drop_reason_id: "d61f7e92-39cb-48ac-8d31-89621ef00a32",
    #           register_reason_id: nil
    #         }
    #       ]
    #     }
    #   }

    #   create =
    #     Absinthe.data(
    #       create_doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: create_variables,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_result_not_empty(create.result, [:id, :type, :reasons])

    #   list_doc = GeneratedGraphQL.list_student_service_logs()

    #   datamanager = %{
    #     student_service_id: "ae0d402d-6d23-427f-9885-a9a0fb1cce78",
    #     datamanager: %{
    #       skip: 0,
    #       take: 35,
    #       sorted: [
    #         %{name: "date", direction: "ASCENDING"},
    #         %{name: "type_value", direction: "ASCENDING"}
    #       ],
    #       requires_counts: true,
    #       search: [],
    #       where: []
    #     }
    #   }

    #   list =
    #     Absinthe.data(
    #       list_doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: datamanager,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_field_in_results(list.results, "date", "2025-02-01")
    #   assert_field_in_results(list.results, "type_value", "ឈប់រៀន")
    #   assert_field_in_results(list.results, "calc_name", "{ផ្លាស់ប្តូរទីលំនៅ}")

    #   update_variables = %{
    #     input: %{
    #       id: id,
    #       date: "2025-02-02",
    #       type: "REGISTER",
    #       student_service_id: "ae0d402d-6d23-427f-9885-a9a0fb1cce78",
    #       reasons: [
    #         %{
    #           id: Ash.UUID.generate(),
    #           drop_reason_id: "d61f7e92-39cb-48ac-8d31-89621ef00a32",
    #           register_reason_id: "5b428abb-0bd6-416a-ae7f-5f6cddf0d2e9"
    #         }
    #       ]
    #     }
    #   }

    #   update =
    #     Absinthe.data(
    #       create_doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: update_variables,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_result_not_empty(update.result, [:id, :type, :reasons])
    # end

    # test "transfer" do
    #   doc = GeneratedGraphQL.create_student_service_transfer()

    #   variables = %{
    #     input: %{
    #       from_id: "daac6556-9ae8-4d62-ba9f-9768a0995716",
    #       service_detail_id: "8810a2b7-5fcc-4a58-b999-abf33121cee0",
    #       transfer_date: "2025-02-02T17:00:16Z"
    #     }
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor()
    #     )

    #   assert data.id != nil and data.id != ""
    # end

    # test "batch-upgrade" do
    #   doc = GeneratedGraphQL.batch_upgrade_student_service()

    #   variables = %{
    #     input: %{
    #       student_service_ids: [
    #         "daac6556-9ae8-4d62-ba9f-9768a0995716",
    #         "b35b7afa-2506-4d6b-804d-9c843fa20798"
    #       ],
    #       note: "Batch Upgrade",
    #       service_detail_id: "7be9395c-a788-446f-96bb-e4dbf7827f3b",
    #       service_type_id: "e1b9d1f1-90f6-4c46-9196-8c1e9ddf5a1e",
    #       shift_type: "FULLTIME",
    #       study_year_id: "76863586-4f40-4975-8ba8-08d0c16a872b"
    #     }
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor()
    #     )

    #   assert data == true
    # end

    # test "export-new-student-list by select" do
    #   doc = GeneratedGraphQL.export_new_student_list_data()

    #   variables = %{
    #     student_service_ids: [],
    #     service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"]
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_field_in_results(data, "student.name", "ទុន ចំរ៉ើន")
    #   assert_field_in_results(data, "student.latin", "TUN CHAM ROEUN")
    #   assert_field_in_results(data, "student.dob", "1999-01-10")
    #   assert_field_in_results(data, "student.current_address.address", "ស្ពានកណ្តោល/បវេល/បវេល/បាត់ដំបង")
    #   assert_field_in_results(data, "student.pob_address.address", "ស្វាយជ្រុំ/សំរោង/សូទ្រនិគម/សៀមរាប")
    #   assert_field_in_results(data, "student.i18n_gender.name_km", "ប្រុស")
    #   assert_field_in_results(data, "student.mother.name", "យិន ចាន់ធឿន")
    #   assert_field_in_results(data, "student.mother.tel", "085885629")
    #   assert_field_in_results(data, "student.father.name", "តេស្ត")
    #   assert_field_in_results(data, "student.father.tel", "0921160080")
    #   assert_field_in_results(data, "study_year.name_km", "២០២០-២០២១")
    #   assert_field_in_results(data, "service_name.name_km", "12 ក")
    # end

    # test "export-bio-check-list" do
    #   doc = GeneratedGraphQL.export_bio_check_list_data()

    #   variables = %{
    #     study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
    #     service_detail_ids: [
    #       "8549ce78-70b7-4188-989b-367efbad967b"
    #     ],
    #     student_service_ids: []
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor(),
    #       context: %{
    #         language: :km,
    #         study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
    #         student_service_ids: [],
    #         service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"]
    #       }
    #     )

    #   assert_field_in_results(data, "study_year.name_en", "2020-2021")
    #   assert_field_in_results(data, "study_year.name_km", "២០២០-២០២១")
    #   assert_field_in_results(data, "service_name.name_en", "12 A")
    #   assert_field_in_results(data, "service_name.name_km", "12 ក")

    #   data = data |> List.first()
    #   student_services = data.student_services

    #   assert_field_in_results(student_services, "student.name", "ទុន ចំរ៉ើន")
    #   assert_field_in_results(student_services, "student.latin", "TUN CHAM ROEUN")
    #   assert_field_in_results(student_services, "student.gender_value", "ប្រុស")

    #   assert_field_in_results(
    #     student_services,
    #     "student.s3_profile_uri",
    #     "s3://pks-bucket-prod/uploads/1696520673-IMG_7643.JPG"
    #   )

    #   assert_field_in_results(student_services, "student.dob", "1999-01-10")

    #   assert_field_in_results(
    #     student_services,
    #     "student.current_address.address",
    #     "ស្ពានកណ្តោល/បវេល/បវេល/បាត់ដំបង"
    #   )

    #   assert_field_in_results(
    #     student_services,
    #     "student.pob_address.address",
    #     "ស្វាយជ្រុំ/សំរោង/សូទ្រនិគម/សៀមរាប"
    #   )

    #   assert_field_in_results(student_services, "student.mother.name", "យិន ចាន់ធឿន")
    #   assert_field_in_results(student_services, "student.mother.tel", "085885629")
    #   assert_field_in_results(student_services, "student.father.name", "តេស្ត")
    #   assert_field_in_results(student_services, "student.father.tel", "0921160080")
    # end

    # test "export-certificate-of-education" do
    #   doc = GeneratedGraphQL.export_certificate_of_education_data()

    #   variables = %{
    #     study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
    #     service_detail_ids: [
    #       "8549ce78-70b7-4188-989b-367efbad967b"
    #     ],
    #     student_service_ids: []
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor(),
    #       context: %{
    #         language: :km,
    #         study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7",
    #         student_service_ids: [],
    #         service_detail_ids: ["8549ce78-70b7-4188-989b-367efbad967b"]
    #       }
    #     )

    #   assert_field_in_results(data.student_services, "student.name", "ទុន ចំរ៉ើន")
    #   assert_field_in_results(data.student_services, "student.latin", "TUN CHAM ROEUN")

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.s3_profile_uri",
    #     "s3://pks-bucket-prod/uploads/1696520673-IMG_7643.JPG"
    #   )

    #   assert_field_in_results(data.student_services, "student.dob", "1999-01-10")

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.village.name_en",
    #     "Spean Kandaol"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.village.name_km",
    #     "ស្ពានកណ្តោល"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.commune.name_en",
    #     "Bavel"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.commune.name_km",
    #     "បវេល"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.district.name_en",
    #     "Bavel"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.district.name_km",
    #     "បវេល"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.province.name_en",
    #     "Battambang"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.current_address.province.name_km",
    #     "បាត់ដំបង"
    #   )

    #   assert_field_in_results(data.student_services, "student.i18n_gender.name_en", "Male")
    #   assert_field_in_results(data.student_services, "student.i18n_gender.name_km", "ប្រុស")

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.village.name_en",
    #     "Svay Chhrum"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.village.name_km",
    #     "ស្វាយជ្រុំ"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.commune.name_en",
    #     "Samrong"
    #   )

    #   assert_field_in_results(data.student_services, "student.pob_address.commune.name_km", "សំរោង")

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.district.name_en",
    #     "Sotr Nikum"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.district.name_km",
    #     "សូទ្រនិគម"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.province.name_en",
    #     "Siem Reap"
    #   )

    #   assert_field_in_results(
    #     data.student_services,
    #     "student.pob_address.province.name_km",
    #     "សៀមរាប"
    #   )

    #   assert_field_in_results(data.student_services, "student.mother.name", "យិន ចាន់ធឿន")
    #   assert_field_in_results(data.student_services, "student.mother.latin", "-")
    #   assert_field_in_results(data.student_services, "student.mother.tel", "085885629")
    #   assert_field_in_results(data.student_services, "student.mother.i18n_job.name_en", "Seller")
    #   assert_field_in_results(data.student_services, "student.mother.i18n_job.name_km", "លក់ដូរ")

    #   assert_field_in_results(data.student_services, "student.father.name", "តេស្ត")
    #   assert_field_in_results(data.student_services, "student.father.latin", "-")
    #   assert_field_in_results(data.student_services, "student.father.tel", "0921160080")
    #   assert_field_in_results(data.student_services, "student.father.i18n_job.name_en", "Seller")
    #   assert_field_in_results(data.student_services, "student.father.i18n_job.name_km", "លក់ដូរ")

    #   assert_field_in_results(data.student_services, "service_name.name_en", "12 A")
    #   assert_field_in_results(data.student_services, "service_name.name_km", "12 ក")
    # end

    # test "export-student-profile" do
    #   doc = GeneratedGraphQL.export_student_profile_data()

    #   variables = %{
    #     service_detail_ids: [
    #       "8549ce78-70b7-4188-989b-367efbad967b"
    #     ],
    #     student_service_ids: []
    #   }

    #   data =
    #     Absinthe.data(
    #       doc,
    #       SmsWeb.GraphqlSchema,
    #       variables: variables,
    #       actor: test_actor(),
    #       context: %{language: :km}
    #     )

    #   assert_field_in_results(data, "student.name", "ណាក់ វណ្ណា")

    #   assert_field_in_results(
    #     data,
    #     "student.s3_profile_uri",
    #     "s3://pks-bucket-prod/placeholder.png"
    #   )
    # end
  end
end
