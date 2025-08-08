defmodule Helper.SortingDirection do
  require Ash.Sort
  import Ash.Expr

  def transform(input) do
    input
    |> Enum.map(&parse_input/1)
    |> Enum.map(&transform_direction/1)
    |> Enum.reverse()
  end

  defp transform_direction(%{name: [field], direction: direction}) do
    {field, direction}
  end

  defp transform_direction(%{name: [_field | _rest] = field_list, direction: direction}) do
    field = List.last(field_list)
    path = List.delete_at(field_list, -1)
    {Ash.Sort.expr_sort(^ref(path, field)), direction}
  end

  def parse_input(%{name: name, direction: direction}) do
    %{name: parse_nested_field(name), direction: to_direction(direction)}
  end

  def parse_input(%{"name" => name, "direction" => direction}) do
    %{name: parse_nested_field(name), direction: to_direction(direction)}
  end

  def to_field(field) when is_bitstring(field) do
    field
    |> Recase.to_snake()
    |> String.to_atom()
  end

  def to_direction(:ascending), do: :asc
  def to_direction("ascending"), do: :asc
  def to_direction(:descending), do: :desc
  def to_direction("descending"), do: :desc

  def parse_nested_field(field) do
    field
    |> String.split(".")
    |> Enum.map(&to_field/1)
  end
end
