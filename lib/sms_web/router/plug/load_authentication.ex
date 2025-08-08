defmodule SmsWeb.Router.Plug.LoadAuthentication do
  alias Ash.PlugHelpers
  alias Plug.Conn
  @behaviour Plug

  def init(opts), do: opts

  def call(conn, _opts) do
    conn
    |> retrieve_from_bearer()
    |> set_actor()
  end

  defp retrieve_from_bearer(conn) do
    conn
    |> Conn.get_req_header("authorization")
    |> Stream.filter(&String.starts_with?(&1, "Bearer "))
    |> Stream.map(&String.replace_leading(&1, "Bearer ", ""))
    |> Enum.reduce(conn, fn token, conn ->
      with {:ok, %{"user_metadata" => %{"sub" => subject}}} <-
             Sms.Supabase.Token.verify_and_validate(token),
           {:ok, user} <-
             AccountApp.Resources.User.for_authentication(subject,
               context: %{private: %{ash_authentication?: true}}
             ) do
        conn
        |> Conn.assign(:current_user, user)
      else
        _ -> conn
      end
    end)
  end

  @spec set_actor(Conn.t()) :: Conn.t()
  def set_actor(conn) do
    actor =
      conn
      |> Map.get(:assigns, %{})
      |> Map.get(:current_user)

    conn
    |> PlugHelpers.set_actor(actor)
  end
end
