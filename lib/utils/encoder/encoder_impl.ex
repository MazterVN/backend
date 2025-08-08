defmodule Sms.Util.Encoder.Impl do
  @moduledoc """
  Handles encoding of data structures for JSON serialization with case type conversion.
  Supports conversion to camelCase, snake_case, or atom formats.
  """

  alias Ash.UUID
  alias Sms.Util

  @type case_type :: :camel | :snake | :atom
  @type encodable :: map() | list() | struct() | any()

  @doc """
  Converts a record or list of records into a JSON-encodable format.
  Handles case conversion and sanitization of special types.

  ## Parameters
    * `records` - The data to be encoded
    * `case_type` - The case format to convert to (:camel, :snake, or :atom)

  ## Examples
      iex> codable(%{user_name: "John"}, :camel)
      %{userName: "John"}

      iex> codable(%{user_name: "John"}, :atom)
      %{:user_name => "John"}
  """
  @spec codable(encodable(), case_type()) :: map() | list()
  def codable(records, case_type \\ :camel)
  def codable(nil, _), do: %{}
  def codable(records, case_type), do: sanitize(records, case_type)

  @spec inspect_codable(map() | list()) :: map() | list()
  def inspect_codable(data) when is_map(data) or is_list(data) do
    data
    |> codable(:snake)
  end

  def to_attachment(bucket, key, namespace) do
    cdn_domain = Application.get_env(:sms, :cdn_domain)

    cdn =
      cdn_domain
      |> Path.join(bucket)
      |> Path.join(key)

    %{
      id: UUID.generate(),
      bucket: bucket,
      key: key,
      name: Path.basename(key),
      cdn: cdn,
      uri: Path.join(["s3://", bucket, key]),
      namespace: namespace
    }
  end

  # Record Sanitization
  @doc false
  @spec sanitize(encodable(), case_type()) :: map() | list() | any()
  def sanitize(record, case_type) when is_map(record), do: sanitize_record(record, case_type)

  def sanitize(records, case_type) when is_list(records),
    do: Enum.map(records, &sanitize(&1, case_type))

  def sanitize(record, _case_type), do: record

  # Private Record Sanitization Functions
  defp sanitize_record(%Ash.CiString{} = record, _case_type), do: record

  defp sanitize_record(record, case_type) when is_struct(record) do
    record
    |> Map.from_struct()
    |> sanitize_map_fields(case_type)
  end

  defp sanitize_record(record, case_type) when is_map(record) and not is_struct(record) do
    sanitize_map_fields(record, case_type)
  end

  defp sanitize_map_fields(map, case_type) do
    map
    |> Enum.map(&sanitize_field(&1, case_type))
    |> Enum.reject(&is_nil/1)
    |> Enum.into(%{})
  end

  # Field Sanitization
  defp sanitize_field({_k, %Ecto.Association.NotLoaded{}}, _case_type), do: nil
  defp sanitize_field({:__order__, _}, _case_type), do: nil
  defp sanitize_field({:__lateral_join_source__, _}, _case_type), do: nil
  defp sanitize_field({_k, %Ecto.Schema.Metadata{}}, _case_type), do: nil
  defp sanitize_field({_k, %Ash.NotLoaded{}}, _case_type), do: nil
  defp sanitize_field({_k, %{selected: _list}}, _case_type), do: nil
  defp sanitize_field({k, %Ash.CiString{} = v}, case_type), do: {to_field(k, case_type), v}

  defp sanitize_field({k, %{__struct__: mod} = v}, case_type) when mod in [DateTime, Time, Date],
    do: {to_field(k, case_type), v}

  defp sanitize_field({_k, %{} = map}, _case_type) when map_size(map) == 0, do: nil

  defp sanitize_field({k, v}, case_type) when is_atom(v) and v not in [true, false, nil],
    do: {to_field(k, case_type), Util.to_upcase(v)}

  defp sanitize_field({k, v}, case_type), do: {to_field(k, case_type), sanitize(v, case_type)}

  # Case Conversion
  defp to_field(k, :atom), do: Util.to_atom!(k)
  defp to_field(k, :camel), do: Util.to_camel_case!(k)
  defp to_field(k, :snake), do: Util.to_snake_case!(k)
end
