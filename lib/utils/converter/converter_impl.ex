defmodule Sms.Util.Converter.Impl do
  @moduledoc """
  Implementation module for data type conversion utilities.
  """

  def to_float!(data) do
    data
    |> to_string()
    |> Float.parse()
    |> elem(0)
  end

  def to_integer!(data) do
    data
    |> to_string()
    |> Integer.parse()
    |> elem(0)
  end

  def to_atom!(data) when is_atom(data), do: Recase.SnakeCase.convert(data)

  def to_atom!(data) when is_bitstring(data) do
    data
    |> Recase.to_snake()
    |> String.to_atom()
  end

  def to_atom!(data), do: data

  def to_string!(data) when is_atom(data), do: Atom.to_string(data)
  def to_string!(data) when is_bitstring(data), do: data
  def to_string!(data), do: data
end
