defmodule SmsWeb.NuxtChannel do
  use SmsWeb, :channel

  @impl true
  def join("nuxt:lobby", payload, socket) do
    if authorized?(payload) do
      {:ok, socket}
    else
      {:error, %{reason: "unauthorized"}}
    end
  end

  @impl true
  def handle_in("ping", payload, socket) do
    {:reply, {:ok, payload}, socket}
  end

  @impl true
  def handle_in("on:message", _params, socket) do
    actor = get_actor(socket)
    payload = %{actor: actor, message: "hello from phoenix channel"}
    push(socket, "on:message", codable(payload))
    {:noreply, socket}
  end

  def handle_in(_event_name, _payload, socket) do
    {:noreply, socket}
  end

  # Add authorization logic here as required.
  defp authorized?(_payload) do
    true
  end
end
