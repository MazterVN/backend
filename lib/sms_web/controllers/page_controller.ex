defmodule SmsWeb.PageController do
  use SmsWeb, :controller
  alias Sms.Util
  @folder "uploads/"
  alias ExAws.S3
  import Sqids.Hacks, only: [dialyzed_ctx: 1]
  @context Sqids.new!()

  def home(conn, _params) do
    # The home page is often custom made,
    # so skip the default app layout.
    render(conn, :home, layout: false)
  end

  defp generate_prefixed_image_name(filename) do
    numbers = [
      Enum.random(0..9),
      Enum.random(0..9),
      Enum.random(0..9)
    ]

    hash = Sqids.encode!(dialyzed_ctx(@context), numbers)
    "#{hash}-#{filename}"
  end

  def upload(
        conn,
        %{
          "file" => %Plug.Upload{
            path: path,
            filename: filename
          }
        } = params
      ) do
    namespace = Map.get(params, "namespace")
    bucket = Application.fetch_env!(:sms, :bucket)

    key =
      @folder
      |> Path.join(generate_prefixed_image_name(filename))

    {:ok, _} =
      path
      |> S3.Upload.stream_file()
      |> S3.upload(bucket, key)
      |> ExAws.request()

    payload = Util.to_attachment(bucket, key, namespace)

    conn
    |> json(payload)
  end

  def health(conn, _params) do
    container_image = Application.get_env(:sms, :container_image) || ":latest"
    release = String.split(container_image, ":") |> List.last()

    json(conn, %{
      time_now: Timex.now("Asia/Phnom_Penh"),
      version: release,
      status: "ok"
    })
  end

  def connected_nodes(conn, _params) do
    json(conn, %{
      time_now: Timex.now("Asia/Phnom_Penh"),
      connected_nodes: Node.list(:known)
    })
  end

  def api_login(conn, _params) do
    json(conn, Util.codable(conn.assigns.current_user))
  end

  def api_authorize(conn, _params) do
    json(conn, Util.codable(conn.assigns.current_user))
  end

  def api_logout(conn, _params) do
    conn = clear_session(conn)

    json(conn, %{
      message: "Logged out successfully!"
    })
  end

  def api_protected(conn, _params) do
    conn.assigns.current_user
    |> Util.codable()

    json(conn, %{
      message: "Hello mobile protected"
    })
  end
end
