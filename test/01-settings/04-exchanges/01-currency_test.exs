defmodule Test.Settings.Exchanges.CurrencyTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_upsert_currency()

  @id_khr Ash.UUID.generate()
  @symbol_khr "KHR"
  @flag_khr "🇰🇭"
  @symbol_usd "USD"
  @flag_usd "🇺🇸"

  @create_variables %{
    input: %{
      id: @id_khr,
      symbol: @symbol_khr,
      flag: @flag_khr
    }
  }
  describe "working with currencies feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@create_variables.input.id, data.result.id)
      assert_match(@create_variables.input.symbol, data.result.symbol)
      assert_match(@create_variables.input.flag, data.result.flag)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_currencies()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :symbol, :flag])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_currencies()

      variables = datamanager_config(["symbol"], @symbol_khr)

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :symbol, @symbol_khr)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_currency()

      variables = %{
        id: @create_variables.input.id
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
        :symbol,
        :flag
      ])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_currency()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          symbol: @symbol_usd,
          flag: @flag_usd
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
      assert_match(variables.input.symbol, data.result.symbol)
      assert_match(variables.input.flag, data.result.flag)
    end
  end
end
