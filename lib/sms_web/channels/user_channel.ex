defmodule SmsWeb.UserChannel do
  use SmsWeb, :channel

  def join("user:lobby", _payload, socket) do
    actor = get_actor(socket)
    subscribe_user_change(actor)
    {:ok, socket}
  end

  def handle_in("on:get-user", %{"datamanager" => datamanager}, socket) do
    user =
      AccountApp.Resources.User.read_one!(%{
        datamanager: datamanager
      })

    payload = %{
      user: user
    }

    push(socket, "on:get-user", codable(payload))

    {:noreply, socket}
  end

  def handle_info(
        %Phoenix.Socket.Broadcast{
          topic: "users:all-change:" <> _id,
          payload: %Ash.Notifier.Notification{data: data, from: from}
        },
        socket
      ) do
    if self() != from do
      payload =
        Map.take(data, [:id, :active, :super_user])

      push(socket, "on:users:all-change", codable(payload))
    end

    {:noreply, socket}
  end

  defp subscribe_user_change(%{id: id}) do
    SmsWeb.Endpoint.unsubscribe("users:all-change:#{id}")
    SmsWeb.Endpoint.subscribe("users:all-change:#{id}")
  end

  defp subscribe_user_change(_), do: nil
end
