defmodule SmsWeb.RoomChannel do
  use SmsWeb, :channel

  def join("room:lobby", payload, socket) do
    if authorized?(payload) do
      {:ok, socket}
    else
      {:error, %{reason: "unauthorized"}}
    end
  end

  # Channels can be used in a request/response fashion
  # by sending replies to requests from the client
  def handle_in("ping", _payload, socket) do
    # push(socket, "pong", %{body: "Welcome to Phoenix Chat!"})
    #
    {:reply, {:ok, %{message: "Hello client I am from server"}}, socket}
  end

  def handle_in("broadcast", payload, socket) do
    broadcast!(socket, "pong", %{body: "This is global broadcast!"})
    push(socket, "pong", %{body: "This is local broadcast!"})

    topic_push!(socket, "alert:lobby", "on:alert", %{
      title: "Alert",
      message: "This is a global alert! in current socket"
    })

    {:reply, {:ok, payload}, socket}
  end

  def handle_in("on:complex-data", _payload, socket) do
    payload = %{
      title: "Complex Data",
      message: "This is a complex data!",
      message_case: "This is a complex data! with case",
      children: [
        %{
          title: "Child 1",
          message: "This is child 1"
        },
        %{
          title: "Child 2",
          message: "This is child 2"
        }
      ]
    }

    payload = codable(payload)
    push(socket, "on:complex-data", payload)
    {:noreply, socket}
  end

  # It is also common to receive messages from the client and
  # broadcast to everyone in the current topic (room:lobby).
  def handle_in("shout", payload, socket) do
    broadcast(socket, "shout", payload)
    {:noreply, socket}
  end

  def handle_info(_, socket), do: {:noreply, socket}

  # Add authorization logic here as required.
  defp authorized?(_payload) do
    true
  end
end
