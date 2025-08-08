defmodule Sms.Util.String.Impl do
  @moduledoc """
  Implementation module for string case manipulation utilities.
  """

  def to_upcase(data) when is_atom(data) do
    data
    |> to_string()
    |> String.upcase()
    |> String.to_atom()
  end

  def to_upcase(data) when is_bitstring(data), do: String.upcase(data)

  def to_upcase(data), do: data

  def to_downcase(data) when is_atom(data) do
    data
    |> to_string()
    |> String.downcase()
    |> String.to_atom()
  end

  def to_downcase(data) when is_bitstring(data), do: String.downcase(data)

  def to_downcase(data), do: data

  def to_capitalize(data) when is_atom(data) do
    data
    |> to_string()
    |> String.capitalize()
    |> String.to_atom()
  end

  def to_capitalize(data) when is_bitstring(data), do: String.capitalize(data)

  def to_capitalize(data), do: data

  def to_camel_case!(key) when is_atom(key) or is_bitstring(key) do
    key
    |> to_string!()
    |> Recase.to_camel()
  end

  def to_camel_case!(key), do: key

  def to_snake_case!(key) when is_atom(key) or is_bitstring(key) do
    key
    |> to_string!()
    |> Recase.to_snake()
  end

  def to_snake_case!(key), do: key

  def to_string!(data) when is_atom(data), do: Atom.to_string(data)
  def to_string!(data) when is_bitstring(data), do: data
  def to_string!(data), do: data
end
