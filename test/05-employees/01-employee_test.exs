defmodule Test.EmployeeTest do
  use Sms.FeatureCase, async: true

  describe "working with employee feature by Tester Role" do
    test "list by graphql" do
      doc = GeneratedGraphQL.list_employees()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :name, :latin, :tel])
    end

    test "search by value" do
      doc = GeneratedGraphQL.list_employees()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables:
            datamanager_config(
              [
                "name",
                "latin",
                "localizedGender",
                "localizedType",
                "tel"
              ],
              "AIE HUYKHIM"
            ),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_field_in_results(data.results, :latin, "AIE HUYKHIM")
    end

    test "create new record" do
      doc = GeneratedGraphQL.create_upsert_employee()

      variables = %{
        input: %{
          id: "f47e74f9-93e7-480a-9cf8-5789c371285a",
          name: "តេស្ដ បុគ្គលិក",
          latin: "Test Employee",
          gender: "FEMALE",
          dob: "2025-01-01",
          type: "TEACHER",
          tel: "0123456789"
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
      assert_match(variables.input.tel, data.result.tel)
      assert_match(variables.input.gender, data.result.gender)
      assert_match(variables.input.dob, data.result.dob)
      assert_match(variables.input.type, data.result.type)
    end

    test "edit data by id" do
      doc = GeneratedGraphQL.edit_employee()

      variables = %{
        id: "5ffbc3c4-885b-43de-9a20-dcdce29bb95e"
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [:name, :latin, :gender, :tel, :dob, :type])
    end

    test "update existing record" do
      doc = GeneratedGraphQL.create_upsert_employee()

      variables = %{
        input: %{
          id: "e248ac0a-a37a-4307-8bf7-28387778dd4c",
          name: "អៀ ហ៊ុយឃឹម កែប្រែ",
          latin: "AIE HUYKHIM UPDATE",
          gender: "MALE",
          dob: "1982-02-19",
          type: "TEACHER",
          tel: "061972473"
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
      assert_match(variables.input.tel, data.result.tel)
      assert_match(variables.input.gender, data.result.gender)
      assert_match(variables.input.dob, data.result.dob)
      assert_match(variables.input.type, data.result.type)
    end
  end
end
