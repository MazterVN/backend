defmodule StudentApp.Resources.StudentImage.Dsl.Actions.ToUri do
  require Ash.Query
  alias Sms.Util
  alias StudentApp.Resources.StudentImage
  alias Ash.Query
  use Ash.Resource.Actions.Implementation

  def run(_input, _opts, context) do
    actor = Util.context_actor(context)

    nullable_image =
      StudentImage
      |> Query.filter(is_nil(uri) and not is_nil(file.path))
      |> Query.load(:profile_path)
      |> Ash.read!(actor: actor)

    # Chunk 1000 records to update
    Enum.chunk_every(nullable_image, 1000)
    |> Enum.each(&update_record(&1, actor))

    {:ok, true}
  end

  @spec update_record([Ash.Resource.record()], map()) :: no_return()
  defp update_record(records, actor) do
    s3_leading = "s3://"
    s3_bucket = Application.get_env(:sms, :bucket)
    s3_folder = "uploads"
    uri_prefix = Path.join([s3_leading, s3_bucket, s3_folder])

    Enum.each(records, &update_record(&1, %{uri: create_s3_uri(&1, uri_prefix)}, actor))
    Process.sleep(1000)
    IO.puts("Relaxing for 1 second")
  end

  @spec update_record(Ash.Resource.record(), map(), map()) :: Ash.Resource.record()
  defp update_record(record, params, actor) do
    StudentImage.update!(record, params, actor: actor)
  end

  @spec create_s3_uri(Ash.Resource.record(), String.t()) :: String.t() | nil
  defp create_s3_uri(%{profile_path: profile_path}, uri_prefix) do
    case String.split(profile_path, "?") do
      [path | _rest] ->
        Path.join(uri_prefix, path)

      _ ->
        nil
    end
  end
end
