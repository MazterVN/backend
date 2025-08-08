defmodule Test.Settings.Exchanges.CurrencyBaseTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @currency_doc GeneratedGraphQL.create_upsert_currency()

  @id_khr Ash.UUID.generate()
  @symbol_khr "KHR"
  @flag_khr "🇰🇭"
  @id_usd Ash.UUID.generate()
  @symbol_usd "USD"
  @flag_usd "🇺🇸"
  @id_vnd Ash.UUID.generate()
  @symbol_vnd "VND"
  @flag_vnd "🇻🇳"

  @currency_variables [
    %{
      input: %{
        id: @id_khr,
        symbol: @symbol_khr,
        flag: @flag_khr
      }
    },
    %{
      input: %{
        id: @id_usd,
        symbol: @symbol_usd,
        flag: @flag_usd
      }
    },
    %{
      input: %{
        id: @id_vnd,
        symbol: @symbol_vnd,
        flag: @flag_vnd
      }
    }
  ]

  @create_doc GeneratedGraphQL.create_upsert_currency_base()

  @currency_base_id_1 Ash.UUID.generate()
  @currency_base_id_2 Ash.UUID.generate()
  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      currency_id: @id_khr,
      currency_rates: [
        %{
          id: @currency_base_id_1,
          currency_id: @id_khr,
          rate: 1
        },
        %{
          id: @currency_base_id_2,
          currency_id: @id_usd,
          rate: 2000
        }
      ]
    }
  }

  setup do
    Enum.map(@currency_variables, &Factory.seed(@currency_doc, &1, test_actor()))
    :ok
  end

  describe "working with currency_base feature by Tester Role" do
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
      assert_match(@create_variables.input.currency_id, data.result.currency_id)

      list_struct = data.result.currency_rates
      list_map = @create_variables.input.currency_rates

      assert_list_map_with_list_struct(list_map, list_struct)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_currency_bases()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: %{},
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :currency])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_currency_bases()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables:
            datamanager_config(
              ["currency.symbol", "currency.flag"],
              @symbol_khr
            ),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, "currency.symbol", @symbol_khr)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_currency_base()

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

      assert_result_not_empty(data, [:id, :currency_id, :currency_rates])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_currency_base()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          currency_id: @id_usd,
          currency_rates: [
            %{
              id: @currency_base_id_1,
              currency_id: @id_vnd,
              rate: 50000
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
      assert_match(variables.input.currency_id, data.result.currency_id)

      list_struct = data.result.currency_rates
      list_map = variables.input.currency_rates

      assert_list_map_with_list_struct(list_map, list_struct)
    end
  end
end
