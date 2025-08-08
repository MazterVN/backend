defmodule Sms.FeatureCase do
  use ExUnit.CaseTemplate, async: true
  require Ash.Query

  using do
    quote do
      alias Utils.Absinthe
      alias Sms.GeneratedGraphQL

      import Sms.FeatureCase
    end
  end

  setup tags do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Sms.Repo, shared: not tags[:async])

    # on_exit Ensures that each test has a clean state and doesn't leave hanging database connections.
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)
    :ok
  end

  @spec assert_field_in_results(list(), term(), term()) :: true
  def assert_field_in_results(results, field, expected_value) do
    assert Enum.any?(results, fn data ->
             get_nested_field(data, field) == expected_value
           end),
           "Expected #{field} '#{expected_value}' to be present in results, but it was not found."
  end

  defp get_nested_field(data, field) when is_atom(field) do
    Map.get(data, field)
  end

  defp get_nested_field(data, field) when is_binary(field) do
    field
    |> String.split(".")
    |> Enum.reduce_while(data, fn key, acc ->
      case acc do
        %{} -> {:cont, Map.get(acc, String.to_atom(key))}
        _ -> {:halt, nil}
      end
    end)
  end

  @spec assert_match(expected :: term(), actual :: term()) :: true
  def assert_match(expected, actual) do
    assert expected == actual,
           "Expected name to be '#{inspect(expected, pretty: true)}', but got '#{inspect(actual, pretty: true)}'."
  end

  @spec assert_list_map_with_list_struct(
          list(map()),
          list(struct())
        ) :: :ok | no_return()
  def assert_list_map_with_list_struct(list_map, list_struct) do
    sorted_map = Enum.sort_by(list_map, & &1.id)
    sorted_struct = Enum.sort_by(list_struct, & &1.id)

    Enum.each(Enum.zip(sorted_map, sorted_struct), fn {map, struct} ->
      expected = Map.take(struct, Map.keys(map))

      if map != expected do
        raise """
        Mismatch found:

        Expected (from map_data): #{inspect(map)}
        Actual (from struct_data): #{inspect(expected)}

        Difference: #{inspect(Map.merge(map, expected, fn _key, map_value, struct_value -> %{expected: map_value, actual: struct_value} end))}
        """
      end
    end)
  end

  defp get_actor(user_id) do
    AccountApp.Resources.User
    |> Ash.Query.new()
    |> Ash.Query.set_context(%{
      private: %{
        ash_authentication?: true
      }
    })
    |> Ash.Query.filter(id == ^user_id)
    |> Ash.Query.load([
      :email_or_phone,
      :user_roles,
      :permissions
    ])
    |> Ash.read_one!()
  end

  def test_actor(), do: get_actor(System.get_env("TEST_USER_ID"))

  def test_actor_set_language(_language) do
    test_actor()
  end

  def datamanager_config(fields \\ nil, search_key \\ nil) do
    %{
      datamanager: %{
        skip: 0,
        take: 35,
        requires_counts: true,
        sorted: [],
        search:
          if(fields && search_key,
            do: [%{fields: fields, operator: "CONTAINS", key: search_key, ignore_case: true}],
            else: []
          ),
        where: []
      }
    }
  end

  def assert_results_not_empty(results, keys_to_assert \\ [:id, :value, :inserted_at]) do
    assert length(results) > 0, "Results should not be empty"

    Enum.each(results, fn result ->
      assert_result_keys_present(result, keys_to_assert)
    end)
  end

  def assert_result_not_empty(data, keys_to_assert \\ [:id, :value, :inserted_at]) do
    assert_result_keys_present(data, keys_to_assert)
  end

  defp assert_result_keys_present(result, keys) do
    Enum.each(keys, fn key ->
      value = Map.get(result, key)

      assert value != nil and value != "",
             "#{String.capitalize(Atom.to_string(key))} should not be empty"
    end)
  end
end
