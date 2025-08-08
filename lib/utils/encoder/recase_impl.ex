defmodule Helper.Encoder.Recase.Impl do
  @moduledoc """
  Implementation module for case conversion utilities for JSON data structures.
  """

  def to_snake(nil), do: %{}

  def to_snake(data) when is_map(data) or is_list(data) do
    data
    |> Jason.encode!()
    |> Jason.decode!(keys: &Recase.to_snake/1)
  end

  def to_snake(_), do: %{}

  def to_camel(nil), do: %{}

  def to_camel(data) when is_map(data) or is_list(data) do
    data
    |> Jason.encode!()
    |> Jason.decode!(keys: &Recase.to_camel/1)
  end

  def to_camel(_), do: %{}

  def to_atom(key) when is_binary(key) do
    key
    |> Recase.to_snake()
    |> String.to_atom()
  end

  def to_atom(key) when is_atom(key), do: key
  def to_atom(_), do: nil
end
