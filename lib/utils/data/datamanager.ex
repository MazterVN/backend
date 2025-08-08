defmodule Helper.Datamanager do
  require Ash.Query
  require Ash.Sort
  import Ash.Expr
  alias Ash.Query
  alias Helper.{SortingDirection, ConditionConverter}
  use Ash.Resource.Preparation

  def prepare(query, _opts, _context) do
    Query.before_action(query, &to_query/1)
  end

  def to_query(query, %Ash.Resource.Preparation.Context{} = _context) do
    Query.before_action(query, &to_query/1)
  end

  def to_query(%Query{arguments: %{datamanager: params} = args} = query) do
    query
    |> apply_sorted(params[:sorted])
    |> apply_sorted(params["sorted"])
    |> apply_where(params[:where])
    |> apply_where(params["where"])
    |> apply_search(params[:search])
    |> apply_search(params["search"])
    |> apply_skip(params[:skip])
    |> apply_skip(params["skip"])
    |> apply_take(params[:take])
    |> apply_take(params["take"])
    |> apply_lang_filter(args[:language])
    |> apply_lang_filter(args["language"])
    |> apply_params(params[:params])
    |> apply_params(params["params"])
    |> apply_search_priority(params)
    |> apply_search_priority(params[:params])
    |> apply_search_priority(params["params"])
  end

  def to_query(%Query{arguments: args} = query), do: apply_lang_filter(query, args[:language])
  def to_query(query), do: query

  defp apply_search_priority(query, %{
         where: [%{value: value, operator: :contains, field: field} | _]
       }) do
    fields = prepare_field(field)
    apply_search_priority_expr(query, fields, value)
  end

  defp apply_search_priority(query, %{"searchPriority" => %{"field" => field, "value" => value}}) do
    fields = prepare_field(field)
    apply_search_priority_expr(query, fields, value)
  end

  defp apply_search_priority(query, _), do: query

  defp apply_search_priority_expr(query, [field], value) do
    query
    |> Ash.Query.sort([Ash.Sort.expr_sort(fragment("POSITION(? IN ?)", ^value, ^ref(field)))])
  end

  defp apply_search_priority_expr(query, [_head | _tail] = fields, value) do
    # Filter nested field [:student, :parent, :name] -> {[:student, :parents], [:name]}
    {path, [field]} = Enum.split(fields, -1)

    query
    |> Ash.Query.sort([
      Ash.Sort.expr_sort(fragment("POSITION(? IN ?)", ^value, ^ref(path, field)))
    ])
  end

  defp apply_params(query, params) when is_nil(params), do: query
  defp apply_params(query, params), do: apply_lang_filter(query, params["language"])

  defp apply_lang_filter(query, nil), do: query

  defp apply_lang_filter(query, language), do: Query.filter(query, language == ^language)

  defp apply_sorted(query, sort_list) when is_nil(sort_list), do: query

  defp apply_sorted(query, sort_list),
    do: Query.sort(query, SortingDirection.transform(sort_list), prepend?: true)

  defp apply_where(query, where) when is_nil(where), do: query

  defp apply_where(query, [where]),
    do: Query.filter_input(query, ConditionConverter.convert(where))

  defp apply_where(query, [where | rest]),
    do: apply_where(Query.filter_input(query, ConditionConverter.convert(where)), rest)

  defp apply_where(query, _), do: query

  defp apply_search(query, nil), do: query

  defp apply_search(query, [search]) do
    fields = prepare_search_fields(search[:fields] || search["fields"] || [])

    value = search[:key] || search["key"]

    expressions =
      for field_list <- fields do
        apply_search_expr(field_list, value)
      end

    Query.filter_input(query, or: expressions)
  end

  defp apply_search(query, _), do: query

  defp prepare_search_fields(fields), do: Enum.map(fields, &prepare_field/1)

  defp prepare_field(field) do
    field
    |> String.split(".")
    |> Enum.map(&Recase.to_snake/1)
    |> Enum.map(&String.to_atom/1)
  end

  defp apply_search_expr([field], value), do: Ash.Expr.expr(ilike(^ref(field), ^"%#{value}%"))

  defp apply_search_expr([_head | _tail] = fields, value) do
    # Filter nested field [:student, :parent, :name] -> {[:student, :parents], [:name]}
    {path, [field]} = Enum.split(fields, -1)
    Ash.Expr.expr(ilike(^ref(path, field), ^"%#{value}%"))
  end

  defp apply_skip(query, skip) when is_nil(skip), do: query
  defp apply_skip(query, skip), do: Query.offset(query, skip)

  defp apply_take(query, take) when is_nil(take), do: query
  defp apply_take(query, take), do: Query.limit(query, take)

  def sample do
    %{
      "datamanager" => %{
        "requiresCounts" => true,
        "search" => [
          %{
            "fields" => [
              "student.name",
              "student.latin",
              "student.tel",
              "studyYears.name",
              "serviceDetail.serviceNames.name",
              "serviceTypes.name"
            ],
            "operator" => "contains",
            "key" => "tun cham",
            "ignoreCase" => true
          }
        ],
        "skip" => 0,
        "sorted" => [
          %{"direction" => "ascending", "name" => "serviceDetail.serviceNameManual.name"},
          %{"direction" => "ascending", "name" => "student.name"},
          %{"direction" => "descending", "name" => "studyYearManual.name"}
        ],
        "take" => 35,
        "where" => [
          %{
            "isComplex" => true,
            "ignoreCase" => true,
            "condition" => "and",
            "predicates" => [
              %{
                "isComplex" => true,
                "ignoreCase" => true,
                "condition" => "and",
                "predicates" => [
                  %{
                    "isComplex" => false,
                    "field" => "student.name",
                    "operator" => "contains",
                    "value" => "ទុន ចំរ៉ើន updated",
                    "ignoreCase" => true
                  },
                  %{
                    "isComplex" => false,
                    "field" => "studyYearId",
                    "operator" => "equal",
                    "value" => "AB32B758-E0E0-4CDD-B9EE-3245E9498874",
                    "ignoreCase" => true
                  }
                ]
              },
              %{
                "isComplex" => true,
                "ignoreCase" => true,
                "condition" => "or",
                "predicates" => [
                  %{
                    "isComplex" => false,
                    "field" => "student.tel",
                    "operator" => "contains",
                    "value" => "0964962424",
                    "ignoreCase" => true
                  },
                  %{
                    "isComplex" => false,
                    "field" => "student.gender",
                    "operator" => "equal",
                    "value" => "male",
                    "ignoreCase" => false
                  }
                ]
              }
            ]
          }
        ]
      },
      "language" => "KM"
    }
  end
end
