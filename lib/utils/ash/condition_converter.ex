defmodule Helper.ConditionConverter do
  require Ash.Query
  import Ash.Expr

  def convert(%{condition: :or, predicates: predicates}) do
    {:or, convert_predicates(predicates)}
  end

  def convert(%{"condition" => "or", "predicates" => predicates}) do
    {:or, convert_predicates(predicates)}
  end

  def convert(%{condition: :and, predicates: predicates}) do
    {:and, convert_predicates(predicates)}
  end

  def convert(%{"condition" => "and", "predicates" => predicates}) do
    {:and, convert_predicates(predicates)}
  end

  def convert(%{field: field, operator: operator, value: value}) do
    convert_operator(parse_nested_field(field), operator, value)
  end

  def convert(%{"field" => field, "operator" => operator, "value" => value}) do
    convert_operator(parse_nested_field(field), operator, value)
  end

  defp convert_predicates(predicates) do
    Enum.map(predicates, &convert/1)
  end

  defp convert_operator([field], operator, value) do
    convert_operator(field, operator, value)
  end

  defp convert_operator([_field | _rest] = field_list, operator, value)
       when operator in [
              :contains,
              :startswith,
              :endswith,
              :isnull,
              :isnotnull,
              "contains",
              "startswith",
              "endswith",
              "isnull",
              "isnotnull"
            ] do
    [field | rest] = Enum.reverse(field_list)

    path =
      rest
      |> Enum.reverse()

    convert_operator(field, path, operator, value)
  end

  defp convert_operator([field | rest], operator, value) do
    {field, convert_operator(rest, operator, value)}
  end

  defp convert_operator(field, op, value) when op in [:equal, "equal"],
    do: {field, [equals: value]}

  defp convert_operator(field, op, value) when op in [:greaterthan, "greaterthan"],
    do: {field, [greater_than: value]}

  defp convert_operator(field, op, value) when op in [:greaterthanorequal, "greaterthanorequal"],
    do: {field, [greater_than_or_equal: value]}

  defp convert_operator(field, op, value) when op in [:lessthan, "lessthan"],
    do: {field, [less_than: value]}

  defp convert_operator(field, op, value) when op in [:lessthanorequal, "lessthanorequal"],
    do: {field, [less_than_or_equal: value]}

  defp convert_operator(field, op, value) when op in [:notequal, "notequal"],
    do: {field, [not_equals: value]}

  defp convert_operator(field, op, value) when op in [:contains, "contains"] do
    [Ash.Expr.expr(contains(^ref(field), ^%Ash.CiString{string: value}))]
  end

  defp convert_operator(field, op, value) when op in [:startswith, "startswith"] do
    [
      Ash.Expr.expr(ilike(^ref(field), ^"#{value}%"))
    ]
  end

  defp convert_operator(field, op, value) when op in [:endswith, "endswith"] do
    [
      Ash.Expr.expr(ilike(^ref(field), ^"%#{value}"))
    ]
  end

  defp convert_operator(field, op, _value) when op in [:isnull, "isnull"] do
    [
      Ash.Expr.expr(is_nil(^ref(field)))
    ]
  end

  defp convert_operator(field, op, _value) when op in [:isnotnull, "isnotnull"] do
    [
      Ash.Expr.expr(not is_nil(^ref(field)))
    ]
  end

  defp convert_operator(_, op, value) when op in [:and, "and"], do: convert(value)
  defp convert_operator(_, op, value) when op in [:or, "or"], do: convert(value)
  defp convert_operator(_, _, _), do: nil

  defp convert_operator(field, path, op, value) when op in [:contains, "contains"] do
    [Ash.Expr.expr(contains(^ref(path, field), ^%Ash.CiString{string: value}))]
  end

  defp convert_operator(field, path, op, value) when op in [:startswith, "startswith"] do
    [
      Ash.Expr.expr(ilike(^ref(path, field), ^"#{value}%"))
    ]
  end

  defp convert_operator(field, path, op, value) when op in [:endswith, "endswith"] do
    [
      Ash.Expr.expr(ilike(^ref(path, field), ^"%#{value}"))
    ]
  end

  defp convert_operator(field, path, op, _value) when op in [:isnull, "isnull"] do
    [
      Ash.Expr.expr(is_nil(^ref(path, field)))
    ]
  end

  defp convert_operator(field, path, op, _value) when op in [:isnotnull, "isnotnull"] do
    [
      Ash.Expr.expr(not is_nil(^ref(path, field)))
    ]
  end

  defp parse_nested_field(field) do
    String.split(field, ".")
    |> Enum.map(&to_field/1)
  end

  defp to_field(field) when is_bitstring(field) do
    field
    |> Recase.to_snake()
    |> String.to_atom()
  end
end
