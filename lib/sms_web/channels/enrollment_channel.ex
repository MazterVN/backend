defmodule SmsWeb.EnrollmentChannel do
  use SmsWeb, :channel
  @impl true
  def join("enrollment:lobby", payload, socket) do
    if authorized?(payload) do
      {:ok, socket}
    else
      {:error, %{reason: "unauthorized"}}
    end
  end

  @impl true
  def handle_in(
        "on:student-info",
        %{"studentId" => _student_id, "enrollmentSettingId" => _enrollment_setting_id},
        socket
      ) do
    {:noreply, socket}
  end

  def handle_in(
        "on:enrollment:create",
        _params,
        socket
      ) do
    {:noreply, socket}
  end

  def handle_in("on:enrollment:update", _params, socket) do
    {:noreply, socket}
  end

  def handle_in("on:student-service-info", %{"studentId" => _student_id}, socket) do
    {:noreply, socket}
  end

  def handle_in("on:ping", payload, socket) do
    push(socket, "on:pong", Map.put(payload, "pong", "pong"))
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
