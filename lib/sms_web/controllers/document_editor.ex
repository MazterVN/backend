defmodule SmsWeb.DocumentEditorController do
  use SmsWeb, :controller
  alias ExAws.S3
  @upload_folder "uploads/"
  def save_to_s3(conn, params) do
    bucket = Application.fetch_env!(:sms, :bucket)
    %{"file" => plug_upload, "filename" => filename} = params
    filename = Path.join(@upload_folder, filename)

    Map.get(plug_upload, :path)
    |> S3.Upload.stream_file()
    |> S3.upload(bucket, filename)
    |> ExAws.request()

    s3_uri =
      "s3://#{bucket}/"
      |> Path.join(filename)

    conn
    |> send_resp(200, s3_uri)
  end
end
