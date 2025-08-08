defmodule Test.StudentNoteTest do
  use Sms.FeatureCase, async: false

  describe "working with student-note feature by Tester Role" do
    test "list by graphql" do
      doc = GeneratedGraphQL.list_student_notes()

      variables = %{
        datamanager: %{
          skip: 0,
          take: 35,
          search: [
            %{
              fields: ["title"],
              operator: "CONTAINS",
              key: "ឌឺដាក់គ្នា",
              ignore_case: true
            }
          ],
          requires_counts: true,
          sorted: [],
          where: []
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

      assert_results_not_empty(data.results, [:id, :title, :note_at, :inserted_at])
    end

    test "create edit update and get-report" do
      create_doc = GeneratedGraphQL.create_related_student_note()

      student_note_id = Ash.UUID.generate()

      create_variables = %{
        input: %{
          id: student_note_id,
          title: "អត់ចូលរៀន",
          note: "# All the student below never study",
          note_at: "2025-02-07T01:36:33Z",
          attachments: [
            %{
              id: Ash.UUID.generate(),
              bucket: "pks-bucket-prod",
              key: "uploads/9a8d41ad-5deb-48f7-96ea-56f057e28b69-Testing.docx",
              type: "WARNING_LETTER",
              namespace: "ALL"
            },
            %{
              id: Ash.UUID.generate(),
              bucket: "pks-bucket-prod",
              key: "uploads/e419af0d-690e-4a26-bb70-9e9b2f25c0ee-Document.docx",
              type: "CONTRACT",
              namespace: "ALL"
            }
          ],
          student_note_student_services: [
            %{
              id: Ash.UUID.generate(),
              student_service_id: "f08468f3-dd0a-4d91-90a1-c65e65c0cc06"
            },
            %{
              id: Ash.UUID.generate(),
              student_service_id: "84ac67e0-9515-41ae-acaf-46654bafcaf7"
            }
          ],
          student_note_student_parents: [
            %{
              id: Ash.UUID.generate(),
              student_parent_id: "0043b8e4-c58a-4fbf-9478-da8fe8349f90"
            },
            %{
              id: Ash.UUID.generate(),
              student_parent_id: "00181f76-05c5-49f3-b259-e0fccf7feb8d"
            }
          ],
          student_note_employees: [
            %{
              id: Ash.UUID.generate(),
              employee_id: "20671cd3-7931-413e-9a2a-56c56d1d605d"
            },
            %{
              id: Ash.UUID.generate(),
              employee_id: "e248ac0a-a37a-4307-8bf7-28387778dd4c"
            }
          ]
        }
      }

      created =
        Absinthe.data(
          create_doc,
          SmsWeb.GraphqlSchema,
          variables: create_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_variables.input.id, created.result.id)
      assert_match(create_variables.input.title, created.result.title)

      list_struct =
        created.result.attachments

      list_map =
        create_variables.input.attachments

      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct =
        created.result.student_note_student_services

      list_map =
        create_variables.input.student_note_student_services

      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct =
        created.result.student_note_student_parents

      list_map =
        create_variables.input.student_note_student_parents

      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct =
        created.result.student_note_employees

      list_map =
        create_variables.input.student_note_employees

      assert_list_map_with_list_struct(list_map, list_struct)
      Process.sleep(500)
      # End of Create

      edit_doc = GeneratedGraphQL.edit_student_note()

      edit_variables = %{
        id: student_note_id
      }

      edited =
        Absinthe.data(
          edit_doc,
          SmsWeb.GraphqlSchema,
          variables: edit_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(create_variables.input.id, edited.id)
      assert_match(create_variables.input.title, edited.title)

      list_struct = edited.attachments
      list_map = create_variables.input.attachments
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = edited.student_note_student_services
      list_map = create_variables.input.student_note_student_services
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = edited.student_note_student_parents
      list_map = create_variables.input.student_note_student_parents
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = edited.student_note_employees
      list_map = create_variables.input.student_note_employees
      assert_list_map_with_list_struct(list_map, list_struct)
      Process.sleep(500)
      # End of Edit

      update_doc = GeneratedGraphQL.update_related_student_note()

      update_variables = %{
        id: student_note_id,
        input: %{
          id: student_note_id,
          title: "អត់ចូលរៀន កែប្រែ",
          note: "# All the student below never study",
          note_at: "2025-02-07T01:36:33Z",
          attachments: [
            %{
              id: "3cc7d6bd-1926-4817-a155-b4b586498bd3",
              bucket: "pks-bucket-prod",
              key: "uploads/1ddf089e-3dae-414d-a034-c0e550816998-Take-notes.pdf",
              type: "PERFORMANCE_IMPROVEMENT_LETTER",
              namespace: "ALL"
            }
          ],
          student_note_student_services: [
            %{
              id: "d58e46bb-a795-4287-9ce5-c90c92af9288",
              student_service_id: "14c577ef-5204-40c1-95ec-ca615d53efd1"
            }
          ],
          student_note_student_parents: [
            %{
              id: "0b68ba13-b80c-4180-bd0c-1743ecc651b1",
              student_parent_id: "004adc4c-047f-49ee-8655-e5cded762a74"
            }
          ],
          student_note_employees: [
            %{
              id: "ba5ade89-cdc7-4e0d-8562-16c03f6587c4",
              employee_id: "e234053f-82b0-4536-9f0f-c5939fbbd46e"
            }
          ]
        }
      }

      updated =
        Absinthe.data(
          update_doc,
          SmsWeb.GraphqlSchema,
          variables: update_variables,
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_match(update_variables.input.id, updated.result.id)
      assert_match(update_variables.input.title, updated.result.title)

      list_struct = updated.result.attachments
      list_map = update_variables.input.attachments
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = updated.result.student_note_student_services
      list_map = update_variables.input.student_note_student_services
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = updated.result.student_note_student_parents
      list_map = update_variables.input.student_note_student_parents
      assert_list_map_with_list_struct(list_map, list_struct)

      list_struct = updated.result.student_note_employees
      list_map = update_variables.input.student_note_employees
      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
