defmodule Sms.Scripts.S3Restore do
  def run() do
    {output, _exit_code} =
      System.cmd("aws", [
        "s3api",
        "list-object-versions",
        "--bucket",
        "pks-nas",
        "--query",
        "DeleteMarkers[?LastModified>=`2024-10-27T19:05:00+00:00`].{Key: Key, VersionId: VersionId, LastModified: LastModified}",
        "--output",
        "json"
        # "--max-items",
        # "60000000"
      ])

    json_output = Jason.decode!(output, keys: &to_snake/1)

    # Chunk the list into 1000
    Enum.chunk_every(json_output, 1000)
    |> Enum.each(fn objs ->
      objects =
        Enum.map(objs, fn obj ->
          %{
            "Key" => obj.key,
            "VersionId" => obj.version_id
          }
        end)

      object_input = %{
        "Objects" => objects,
        "Quiet" => false
      }

      File.rm("output.json")
      File.write!("output.json", Jason.encode!(object_input))

      # Sleep for 5 seconds
      Process.sleep(5000)

      {_output, _exit_code} =
        System.cmd("aws", [
          "s3api",
          "delete-objects",
          "--bucket",
          "pks-nas",
          "--delete",
          "file://output.json"
        ])
    end)
  end

  defp to_snake(key) when is_binary(key) do
    Recase.to_snake(key)
    |> String.to_atom()
  end

  defp to_snake(key), do: key
end
