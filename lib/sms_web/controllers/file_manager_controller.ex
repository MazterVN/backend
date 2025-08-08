defmodule SmsWeb.FileManagerController do
  use SmsWeb, :controller
  alias Sms.Util
  alias ExAws.S3

  def s3_copy(conn, %{"uris" => source_uris} = params) when is_list(source_uris) do
    namespace = Map.get(params, "namespace") || :all

    attachments =
      s3_copy_to_client(source_uris, namespace)
      |> Enum.map(fn {_source, %{attachment: attachment}} -> attachment end)

    json(conn, attachments)
  end

  def s3_copy(conn, %{"uris" => uris} = params) do
    namespace = Map.get(params, "namespace") || :all
    source_uris = [uris]

    [{_, %{s3_uri: s3_uri, attachment: attachment}}] = s3_copy_to_client(source_uris, namespace)

    json(conn, %{uri: s3_uri, attachment: attachment})
  end

  defp s3_copy_to_client(source_uris, namespace) do
    Sms.s3_copy_files(source_uris)
    |> Enum.map(fn {source, dest_uri} ->
      uri = URI.parse(dest_uri)
      bucket = uri.host
      key = String.trim_leading(uri.path, "/")
      {source, %{s3_uri: dest_uri, attachment: Util.to_attachment(bucket, key, namespace)}}
    end)
  end

  def matches_mime_type?(_file_type, []), do: true

  def matches_mime_type?(file_type, mime_types) when is_list(mime_types) do
    Enum.any?(mime_types, fn mime_type ->
      String.starts_with?(file_type, String.trim_trailing(mime_type, "*"))
    end)
  end

  def matches_mime_type?(_file_type, _), do: true

  def exist?(key, bucket) do
    case String.ends_with?(key, "/") do
      true ->
        resp =
          S3.list_objects(bucket, prefix: key, delimiter: "/")
          |> ExAws.request!()
          |> Map.get(:body)

        length(resp[:common_prefixes]) > 0 || length(resp[:contents]) > 0

      _ ->
        S3.head_object(bucket, key)
        |> ExAws.request()
        |> case do
          {:ok, _} -> true
          _ -> false
        end
    end
  end
end
