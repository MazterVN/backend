defmodule SmsWeb.UserSocket do
  use Phoenix.Socket
  alias Sms.Util
  # A Socket handler
  #
  # It's possible to control the websocket connection and
  # assign values that can be accessed by your channel topics.

  ## Channels

  channel "room:*", SmsWeb.RoomChannel
  channel "alert:*", SmsWeb.AlertChannel
  channel "enrollment:*", SmsWeb.EnrollmentChannel
  channel "cms_page:*", SmsWeb.CmsPageChannel
  channel "cms_blog:*", SmsWeb.CmsBlogChannel
  channel "nuxt:*", SmsWeb.NuxtChannel
  channel "user:*", SmsWeb.UserChannel

  # Socket params are passed from the client and can
  # be used to verify and authenticate a user. After
  # verification, you can put default assigns into
  # the socket that will be set for all channels, ie
  #
  #     {:ok, assign(socket, :user_id, verified_user_id)}
  #
  # To deny connection, return `:error` or `{:error, term}`. To control the
  # response the client receives in that case, [define an error handler in the
  # websocket
  # configuration](https://hexdocs.pm/phoenix/Phoenix.Endpoint.html#socket/3-websocket-configuration).
  #
  # See `Phoenix.Token` documentation for examples in
  # performing token verification on connect.
  @impl true
  def connect(params, socket, _connect_info) do
    case authenticate_user(params) do
      {:ok, user, language, tz} ->
        socket =
          set_actor(user, socket)
          |> Util.assign_socket_context(%{language: Util.to_atom!(language), tz: tz})

        Gettext.put_locale(Util.to_string!(language))

        {:ok, socket}

      :error ->
        {:ok, socket}
    end
  end

  defp authenticate_user(params) do
    with {:ok, token} <- get_token(params),
         {:ok, %{"user_metadata" => %{"sub" => subject}}} <-
           Sms.Supabase.Token.verify_and_validate(token),
         %{"lang" => language, "tz" => tz} <- params,
         {:ok, user} <-
           AccountApp.Resources.User.for_authentication(subject,
             context: %{private: %{ash_authentication?: true}}
           ) do
      {:ok, user, language, tz}
    else
      _ -> :error
    end
  end

  # Socket IDs are topics that allow you to identify all sockets for a given user:
  #
  #     def id(socket), do: "user_socket:#{socket.assigns.user_id}"
  #
  # Would allow you to broadcast a "disconnect" event and terminate
  # all active sockets and channels for a given user:
  #
  #     Elixir.SmsWeb.Endpoint.broadcast("user_socket:#{user.id}", "disconnect", %{})
  #
  # Returning `nil` makes this socket anonymous.
  @impl true
  def id(_socket), do: nil

  defp set_actor(actor, socket) when not is_nil(actor), do: Sms.set_socket_actor(socket, actor)

  defp get_token(params) do
    case Map.get(params, "token") do
      "Bearer " <> token -> {:ok, token}
      "bearer " <> token -> {:ok, token}
      _ -> {:error, :invalid_token}
    end
  end
end
