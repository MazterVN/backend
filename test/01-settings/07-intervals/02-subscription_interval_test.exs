defmodule Test.Settings.Intervals.SubscriptionInterval do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_upsert_subscription_interval()

  @create_mode "AFTER"
  @update_mode "BEFORE"
  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      day: 7,
      mode: @create_mode
    }
  }
  describe "working with subscription_intervals feature by Tester Role" do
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
      assert_match(@create_variables.input.day, data.result.day)
      assert_match(@create_variables.input.mode, data.result.mode)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_subscription_intervals()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :km}
        )

      assert_results_not_empty(data.results, [:id, :day, :mode])
    end

    test "search by value" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_subscription_intervals()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["mode"], @create_mode |> String.downcase()),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :mode, @create_mode)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_subscription_interval()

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
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_subscription_interval()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          day: 4,
          mode: @update_mode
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
      assert_match(variables.input.day, data.result.day)
      assert_match(variables.input.mode, data.result.mode)
    end
  end
end
