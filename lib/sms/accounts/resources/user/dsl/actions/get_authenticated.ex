defmodule AccountApp.Resources.User.Dsl.Actions.GetAuthenticated do
  defmodule Preparations.WithToken do
    alias Ash.Query
    use Ash.Resource.Preparation
    @impl true
    def prepare(query, _opts, _context) do
      access_token = Query.get_argument(query, :access_token)

      Sms.Supabase.Token.verify_and_validate(access_token)
      |> case do
        {:ok, %{"user_metadata" => %{"sub" => subject}}} ->
          query
          # |> Query.set_context(%{})
          |> Query.filter(id == ^subject)

        {:error, error} ->
          message = Keyword.get(error, :message)
          Query.add_error(query, message)

        _ ->
          Query.add_error(query, "Unknown error")
      end
    end
  end
end
