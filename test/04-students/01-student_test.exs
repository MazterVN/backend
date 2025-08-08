defmodule Test.StudentTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_related_student()

  @id Ash.UUID.generate()
  @name "តេស្ដ សិស្ស"
  @latin "Test Student"
  @create_variables %{
    input: %{
      id: @id,
      book_id: "00000",
      name: @name,
      latin: @latin,
      gender: "MALE",
      dob: "2020-01-01",
      tel: "0123456789",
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
      student_relatives: [
        %{
          id: Ash.UUID.generate(),
          related_student_id: "7fd38698-80c5-4236-b1a8-a2f249b3d2c5",
          relative_id: "95cf6c5e-f344-41fb-95d1-03d55c9088f5"
        },
        %{
          id: Ash.UUID.generate(),
          related_student_id: "6601fe1e-c1bb-4bc2-bcdd-bf3bce6579d9",
          relative_id: "12c6246d-7586-46a5-b87e-5812ba16dec9"
        }
      ],
      student_parents: [],
      student_addresses: [],
      student_images: []
    }
  }
  describe "working with student feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_variables,
          actor: test_actor()
        )

      assert_match(@create_variables.input.id, data.result.id)
      assert_match(@create_variables.input.name, data.result.name)
      assert_match(@create_variables.input.latin, data.result.latin)
      assert_match(@create_variables.input.tel, data.result.tel)
      assert_match(@create_variables.input.gender, data.result.gender)
      assert_match(@create_variables.input.dob, data.result.dob)

      list_struct_contacts = data.result.contacts
      list_map_contacts = @create_variables.input.contacts
      assert_list_map_with_list_struct(list_map_contacts, list_struct_contacts)

      list_map_student_relatives = @create_variables.input.student_relatives
      list_struct_student_relatives = data.result.student_relatives
      assert_list_map_with_list_struct(list_map_student_relatives, list_struct_student_relatives)
    end

    test "list by graphql" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_students()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :name, :latin])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_students()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["latin"], @latin),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :latin, @latin)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_student()

      variables = %{
        id: @id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)
    end

    test "update student + related" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.update_related_student()

      variables = %{
        id: @id,
        input: %{
          id: @id,
          book_id: "00000",
          name: "តេស្ដ សិស្ស កែប្រែ",
          latin: "Test Student Update",
          gender: "MALE",
          dob: "2020-01-01",
          tel: "0123456789",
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
          student_relatives: [
            %{
              id: Ash.UUID.generate(),
              related_student_id: "6601fe1e-c1bb-4bc2-bcdd-bf3bce6579d9",
              relative_id: "12c6246d-7586-46a5-b87e-5812ba16dec9"
            },
            %{
              id: Ash.UUID.generate(),
              related_student_id: "7fd38698-80c5-4236-b1a8-a2f249b3d2c5",
              relative_id: "41154cf9-9350-45a5-98e2-1e189a158c3a"
            }
          ],
          student_parents: [
            %{
              id: Ash.UUID.generate(),
              parent_id: "fbf9426c-7308-4f81-a76c-f448df049b61"
            },
            %{
              id: Ash.UUID.generate(),
              parent_id: "fff1c9f9-5994-4f95-8178-f5ff1fbcc3eb"
            }
          ],
          student_addresses: [
            %{
              id: Ash.UUID.generate(),
              type: "CURRENT",
              village_id: "000873d8-ee7e-4391-a81e-20db8ebdfa65",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a6"
            },
            %{
              id: Ash.UUID.generate(),
              type: "POB",
              village_id: "00096907-a247-4c88-8bf4-71c28f8d93d1",
              study_year_id: "b1a7d0b6-8eb6-452a-932f-69e09e5338a7"
            }
          ],
          student_images: [
            %{
              id: Ash.UUID.generate(),
              uri:
                "s3://pks-bucket-prod/uploads/9e33938d-4f7e-444d-ae9f-9f6ca6dfba66-test-dog.jpeg"
            }
          ]
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.name, data.result.name)
      assert_match(variables.input.latin, data.result.latin)
      assert_match(variables.input.gender, data.result.gender)
      assert_match(variables.input.tel, data.result.tel)

      list_struct_contacts = data.result.contacts
      list_map_contacts = variables.input.contacts
      assert_list_map_with_list_struct(list_map_contacts, list_struct_contacts)

      list_map_student_relatives = variables.input.student_relatives
      list_struct_student_relatives = data.result.student_relatives
      assert_list_map_with_list_struct(list_map_student_relatives, list_struct_student_relatives)

      list_struct_student_addresses = data.result.student_addresses
      list_map_student_addresses = variables.input.student_addresses
      assert_list_map_with_list_struct(list_map_student_addresses, list_struct_student_addresses)

      list_map_student_images = variables.input.student_images
      list_struct_student_images = data.result.student_images
      assert_list_map_with_list_struct(list_map_student_images, list_struct_student_images)

      list_map_student_parents = variables.input.student_parents
      list_struct_student_parents = data.result.student_parents
      assert_list_map_with_list_struct(list_map_student_parents, list_struct_student_parents)
    end
  end
end
