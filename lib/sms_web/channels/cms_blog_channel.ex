defmodule SmsWeb.CmsBlogChannel do
  alias CMSApp.Resources.Blog
  use SmsWeb, :channel

  @impl true
  def join("cms_blog:lobby", payload, socket) do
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

  def handle_in("on:cms_blog:id", %{"id" => id}, socket) do
    actor = get_actor(socket)

    cms_blog =
      Blog.by_id(id, actor: actor)
      |> case do
        {:ok, blog} ->
          blog

        _ ->
          %{}
      end

    payload = %{
      cms_blog: cms_blog
    }

    push(socket, "on:cms_blog:id", codable(payload))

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
