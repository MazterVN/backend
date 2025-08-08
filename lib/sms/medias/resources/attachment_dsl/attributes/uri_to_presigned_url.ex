defmodule MediaApp.Resources.Attachment.Dsl.Actions.UriToPresignedUrl do
  alias Sms.Util.Ash.GeneralError
  alias Ash.ActionInput
  use Ash.Resource.Actions.Implementation

  def run(input, _opts, _context) do
    with uri <- ActionInput.get_argument(input, :uri),
         {bucket, key} <- parse_s3_uri(uri),
         config <- ExAws.Config.new(:s3),
         {:ok, url} <- ExAws.S3.presigned_url(config, :get, bucket, key) do
      {:ok, url}
    else
      reason ->
        {:error,
         %GeneralError{
           message: "Failed to get presigned URL: #{inspect(reason)}",
           field: "uri"
         }}
    end
  end

  defp parse_s3_uri(s3_uri) do
    [_protocol, "", bucket | key_parts] = String.split(s3_uri, "/")
    key = Enum.join(key_parts, "/")
    {bucket, key}
  end
end
