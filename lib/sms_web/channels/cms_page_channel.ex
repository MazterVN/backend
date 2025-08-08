defmodule SmsWeb.CmsPageChannel do
  alias CMSApp.Resources.Page
  use SmsWeb, :channel

  @impl true
  def join("cms_page:lobby", payload, socket) do
    if authorized?(payload) do
      {:ok, socket}
    else
      {:error, %{reason: "unauthorized"}}
    end
  end

  # Channels can be used in a request/response fashion
  # by sending replies to requests from the client
  @impl true
  def handle_in("ping", payload, socket) do
    {:reply, {:ok, payload}, socket}
  end

  def handle_in("on:cms_page:slug", %{"slug" => slug}, socket) do
    cms_page =
      Page.by_slug(slug)
      |> case do
        {:ok, page} ->
          page

        _ ->
          %{}
      end
      |> codable()

    payload = %{
      cms_page: cms_page
    }

    push(socket, "on:cms_page:slug", codable(payload))

    {:noreply, socket}
  end

  def handle_in("shout", payload, socket) do
    broadcast(socket, "shout", payload)
    {:noreply, socket}
  end

  def handle_in(_event, _payload, socket) do
    {:noreply, socket}
  end

  # Add authorization logic here as required.
  defp authorized?(_payload) do
    true
  end
end
