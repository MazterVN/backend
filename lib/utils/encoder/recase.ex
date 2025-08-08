defmodule Helper.Encoder.Recase do
  @moduledoc """
  Provides case conversion utilities for JSON data structures.
  Handles conversion between snake_case, camelCase, and atom formats for maps and lists.
  """

  alias Helper.Encoder.Recase.Impl

  defdelegate to_snake(data), to: Impl
  defdelegate to_camel(data), to: Impl
  defdelegate to_atom(key), to: Impl
end
