defmodule Test.Settings.Discounts.DiscountTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @student_doc GeneratedGraphQL.create_related_student()
  @student_id_0 Ash.UUID.generate()
  @student_id_1 Ash.UUID.generate()
  @student_id_2 Ash.UUID.generate()
  @student_vars [
    %{
      input: %{
        id: @student_id_0,
        book_id: "00000",
        name: "វណ្ណា តេស្ដឺ មួយ",
        latin: "Vanna Tester One",
        gender: "MALE",
        dob: "1997-04-10",
        tel: "0123456780",
        contacts: [
          %{
            id: Ash.UUID.generate(),
            type: "TEL",
            value: "0123456780"
          },
          %{
            id: Ash.UUID.generate(),
            type: "TELEGRAM",
            value: "0123456780"
          }
        ],
        student_relatives: [],
        student_parents: [],
        student_addresses: [],
        student_images: []
      }
    },
    %{
      input: %{
        id: @student_id_1,
        book_id: "00000",
        name: "វណ្ណា តេស្ដឺ ពីរ",
        latin: "Vanna Tester Two",
        gender: "MALE",
        dob: "1997-04-11",
        tel: "0123456781",
        contacts: [
          %{
            id: Ash.UUID.generate(),
            type: "TEL",
            value: "0123456781"
          },
          %{
            id: Ash.UUID.generate(),
            type: "TELEGRAM",
            value: "0123456781"
          }
        ],
        student_relatives: [],
        student_parents: [],
        student_addresses: [],
        student_images: []
      }
    },
    %{
      input: %{
        id: @student_id_2,
        book_id: "00000",
        name: "វណ្ណា តេស្ដឺ បី",
        latin: "Vanna Tester Three",
        gender: "MALE",
        dob: "1997-04-12",
        tel: "0123456782",
        contacts: [
          %{
            id: Ash.UUID.generate(),
            type: "TEL",
            value: "0123456782"
          },
          %{
            id: Ash.UUID.generate(),
            type: "TELEGRAM",
            value: "0123456782"
          }
        ],
        student_relatives: [],
        student_parents: [],
        student_addresses: [],
        student_images: []
      }
    }
  ]

  @study_year_doc GeneratedGraphQL.create_related_study_year()
  @study_year_id Ash.UUID.generate()
  @begins_at "2025-01-01"
  @ends_at "2025-12-31"
  @study_year_var %{
    input: %{
      id: @study_year_id,
      name: "Master Record",
      language: "KM",
      begins_at: @begins_at,
      ends_at: @ends_at,
      study_years: [
        %{
          id: Ash.UUID.generate(),
          name: "២០២៥-២០២៦",
          language: "KM",
          begins_at: @begins_at,
          ends_at: @ends_at
        },
        %{
          id: Ash.UUID.generate(),
          name: "2025-2026",
          language: "EN",
          begins_at: @begins_at,
          ends_at: @ends_at
        }
      ]
    }
  }

  @service_type_doc GeneratedGraphQL.create_related_service_type()
  @service_type_id Ash.UUID.generate()
  @service_type_var %{
    input: %{
      id: @service_type_id,
      name: "Master Record",
      language: "KM",
      service_types: [
        %{
          id: Ash.UUID.generate(),
          name: "សិស្សថ្មី",
          language: "KM"
        },
        %{
          id: Ash.UUID.generate(),
          name: "New Enroll",
          language: "EN"
        }
      ]
    }
  }

  @service_name_doc GeneratedGraphQL.create_related_service_name()
  @service_name_id Ash.UUID.generate()
  @service_name_var %{
    input: %{
      id: @service_name_id,
      name: "Master Record",
      language: "KM",
      service_names: [
        %{
          id: Ash.UUID.generate(),
          name: "11 ក",
          language: "KM"
        },
        %{
          id: Ash.UUID.generate(),
          name: "11 A",
          language: "EN"
        }
      ]
    }
  }

  @service_doc GeneratedGraphQL.create_related_upsert_service()
  @service_id Ash.UUID.generate()
  @service_detail_id Ash.UUID.generate()
  @service_var %{
    input: %{
      id: @service_id,
      name: "ថ្នាក់ទី ១១",
      description: "Description",
      begins_at: @begins_at,
      ends_at: @ends_at,
      study_year_id: @study_year_id,
      type: "GRADE",
      service_details: [
        %{
          id: @service_detail_id,
          service_name_id: @service_name_id
        }
      ],
      service_fees: [
        %{
          id: Ash.UUID.generate(),
          month_repeat: 1,
          price: 100,
          fixed_discount: 1
        },
        %{
          id: Ash.UUID.generate(),
          month_repeat: 3,
          price: 300,
          fixed_discount: 3
        },
        %{
          id: Ash.UUID.generate(),
          month_repeat: 6,
          price: 600,
          fixed_discount: 6
        },
        %{
          id: Ash.UUID.generate(),
          month_repeat: 12,
          price: 1200,
          fixed_discount: 12
        }
      ]
    }
  }

  @student_service_doc GeneratedGraphQL.create_upsert_student_service()
  @student_service_id_0 Ash.UUID.generate()
  @student_service_id_1 Ash.UUID.generate()
  @student_service_id_2 Ash.UUID.generate()
  @student_service_vars [
    %{
      input: %{
        id: @student_service_id_0,
        is_active: true,
        student_id: @student_id_0,
        study_year_id: @study_year_id,
        service_detail_id: @service_detail_id,
        service_type_id: @service_type_id,
        shift_type: "FULLTIME",
        note: "Description"
      }
    },
    %{
      input: %{
        id: @student_service_id_1,
        is_active: true,
        student_id: @student_id_1,
        study_year_id: @study_year_id,
        service_detail_id: @service_detail_id,
        service_type_id: @service_type_id,
        shift_type: "FULLTIME",
        note: "Description"
      }
    },
    %{
      input: %{
        id: @student_service_id_2,
        is_active: true,
        student_id: @student_id_2,
        study_year_id: @study_year_id,
        service_detail_id: @service_detail_id,
        service_type_id: @service_type_id,
        shift_type: "FULLTIME",
        note: "Description"
      }
    }
  ]

  setup do
    Enum.map(@student_vars, &Factory.seed(@student_doc, &1, test_actor()))
    Factory.seed(@study_year_doc, @study_year_var, test_actor())
    Factory.seed(@service_type_doc, @service_type_var, test_actor())
    Factory.seed(@service_name_doc, @service_name_var, test_actor())
    Factory.seed(@service_doc, @service_var, test_actor())
    Enum.map(@student_service_vars, &Factory.seed(@student_service_doc, &1, test_actor()))

    :ok
  end

  @create_doc GeneratedGraphQL.create_related_upsert_discount()

  @create_id Ash.UUID.generate()
  @student_service_discount_id_0 Ash.UUID.generate()
  @student_service_discount_id_1 Ash.UUID.generate()
  @create_description "Test Description 50%"
  @update_description "Test Description 80%"
  @create_vars %{
    input: %{
      id: @create_id,
      starts_at: @begins_at <> "T00:00:00Z",
      expires_at: @ends_at <> "T23:59:59Z",
      value: 0.5,
      description: @create_description,
      student_service_discounts: [
        %{
          id: @student_service_discount_id_0,
          student_service_id: @student_service_id_0
        },
        %{
          id: @student_service_discount_id_1,
          student_service_id: @student_service_id_1
        }
      ]
    }
  }
  describe "working with discounts feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_vars,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@create_vars.input.id, data.result.id)
      assert_match(@create_vars.input.value, data.result.value)
      assert_match(@create_vars.input.description, data.result.description)
      assert_match(@create_vars.input.starts_at, data.result.starts_at)
      assert_match(@create_vars.input.expires_at, data.result.expires_at)

      list_struct = data.result.student_service_discounts
      list_map = @create_vars.input.student_service_discounts

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list" do
      Factory.seed(@create_doc, @create_vars, test_actor())
      doc = GeneratedGraphQL.list_discounts()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [
        :id,
        :starts_at,
        :expires_at,
        :value_calc,
        :description,
        :limit_usage_calc
      ])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_vars, test_actor())
      doc = GeneratedGraphQL.list_discounts()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["description"], @create_description),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :description, @create_description)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_vars, test_actor())
      doc = GeneratedGraphQL.edit_discount()

      variables = %{
        id: @create_id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [
        :id,
        :starts_at,
        :expires_at,
        :value,
        :description,
        :student_service_discounts
      ])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_vars, test_actor())
      doc = GeneratedGraphQL.create_related_upsert_discount()

      variables = %{
        input: %{
          id: @create_id,
          starts_at: @begins_at <> "T17:00:00Z",
          expires_at: @ends_at <> "T16:59:59Z",
          value: 0.88,
          description: @update_description,
          student_service_discounts: [
            %{
              id: @student_service_discount_id_0,
              student_service_id: @student_service_id_2
            }
          ]
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.value, data.result.value)
      assert_match(variables.input.description, data.result.description)
      assert_match(variables.input.starts_at, data.result.starts_at)
      assert_match(variables.input.expires_at, data.result.expires_at)

      list_struct = data.result.student_service_discounts
      list_map = variables.input.student_service_discounts

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
