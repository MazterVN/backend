defmodule AccountApp.Resources.User.Dsl.Actions.Login do
  defmodule Preparations.GetUserFromContext do
    use Ash.Resource.Preparation
    alias Ash.Query
    require Ash.Query
    @impl true
    def prepare(query, _opts, context) do
      actor_id =
        context
        |> Map.get(:actor, %{})
        |> Map.get(:id)

      query
      |> Query.filter(id == ^actor_id)
    end
  end

  defmodule Preparations.AssignCookieToken do
    use Ash.Resource.Preparation
    alias Ash.Query
    @impl true
    def prepare(query, _opts, context) do
      cookie_token =
        context
        |> Map.get(:actor, %{})
        |> Map.get(:cookie_token)

      Query.after_action(query, fn _q, records ->
        records =
          Enum.map(records, fn record ->
            Map.put(record, :cookie_token, cookie_token)
          end)

        {:ok, records}
      end)
    end
  end
end
