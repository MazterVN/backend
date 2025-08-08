defmodule Sms.Util.Impl do
  alias Sms.Util.Resource

  def build_validation_map(nil), do: %{}

  def build_validation_map(resources) when is_list(resources) do
    Enum.reduce(resources, %{}, &build_validation_entry/2)
  end

  defp build_validation_entry(resource, acc) do
    map_key =
      resource
      |> to_string()
      |> String.split(".")
      |> Enum.reverse()
      |> hd()
      |> Recase.to_camel()

    Map.put(acc, map_key, Resource.resource_to_validation(resource))
  end
end
