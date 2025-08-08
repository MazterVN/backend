defmodule Sms.Resources.Dsl.Arguments.Datamanager do
  defmodule GradeScore do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          id: [
            type: :uuid
          ],
          score: [
            type: :float
          ],
          months_of_year_id: [
            type: :uuid
          ],
          subject_grouping_detail_id: [
            type: :uuid
          ]
        ]
      ]

    def graphql_type(_), do: :datamanager_grade_score
    def graphql_input_type(_), do: :datamanager_grade_score_input
  end

  defmodule AnyType do
    @moduledoc false

    use Ash.Type

    def graphql_type(_), do: :any_type
    def graphql_input_type(_), do: :any_type

    @impl true
    def storage_type, do: :string

    @impl true
    def cast_input(nil, _), do: {:ok, nil}
    def cast_input(value, _) when is_integer(value), do: {:ok, value}
    def cast_input(value, _) when is_float(value), do: {:ok, value}
    def cast_input(value, _) when is_boolean(value), do: {:ok, value}
    def cast_input(value, _) when is_bitstring(value), do: {:ok, value}
    def cast_input(_, _), do: :error

    @impl true
    def cast_stored(nil, _), do: {:ok, nil}
    def cast_stored(value, _) when is_integer(value), do: {:ok, value}
    def cast_stored(value, _) when is_float(value), do: {:ok, value}
    def cast_stored(value, _) when is_boolean(value), do: {:ok, value}
    def cast_stored(value, _) when is_bitstring(value), do: {:ok, value}
    def cast_stored(_, _), do: :error

    @impl true
    def dump_to_native(nil, _), do: {:ok, nil}
    def dump_to_native(value, _) when is_integer(value), do: {:ok, value}
    def dump_to_native(value, _) when is_float(value), do: {:ok, value}
    def dump_to_native(value, _) when is_boolean(value), do: {:ok, value}
    def dump_to_native(value, _) when is_bitstring(value), do: {:ok, value}
    def dump_to_native(_, _), do: :error
  end

  defmodule SortDirection do
    use Ash.Type.Enum,
      values: [:ascending, :descending]

    def graphql_type(_), do: :datamanager_sort_direction
    def graphql_input_type(_), do: :datamanager_sort_direction

    def graphql_describe_enum_value(:ascending), do: "Ascending"
    def graphql_describe_enum_value(:descending), do: "Descending"
    def graphql_describe_enum_value(_), do: "Unknown"
  end

  defmodule Sort do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          direction: [
            type: SortDirection
          ],
          name: [
            type: :string
          ]
        ]
      ]

    def graphql_type(_), do: :datamanager_sorted
    def graphql_input_type(_), do: :datamanager_sorted_input
  end

  defmodule Condition do
    use Ash.Type.Enum,
      values: [:and, :or]

    def graphql_type(_), do: :datamanager_condition
    def graphql_input_type(_), do: :datamanager_condition

    def graphql_describe_enum_value(:and), do: "And"
    def graphql_describe_enum_value(:or), do: "Or"
    def graphql_describe_enum_value(_), do: "Unknown"
  end

  defmodule Operator do
    use Ash.Type.Enum,
      values: [:contains, :equal, :notequal]

    def graphql_type(_), do: :datamanager_operator
    def graphql_input_type(_), do: :datamanager_operator

    def graphql_describe_enum_value(:contains), do: "Contains"
    def graphql_describe_enum_value(:equal), do: "Equal"
    def graphql_describe_enum_value(:notequal), do: "Not Equal"
    def graphql_describe_enum_value(_), do: "Unknown"
    def graphql_rename_value(other), do: other
  end

  defmodule Predicate do
    use Ash.Type.NewType,
      subtype_of: :map,
      lazy_init?: true,
      constraints: [
        fields: [
          is_complex: [
            type: :boolean
          ],
          ignore_case: [
            type: :boolean
          ],
          condition: [
            type: Condition
          ],
          field: [
            type: :string
          ],
          operator: [
            type: Operator
          ],
          value: [
            type: AnyType
          ],
          predicates: [
            type: {:array, __MODULE__}
          ],
          ignore_accent: [
            type: :boolean
          ]
        ]
      ]

    def graphql_type(_), do: :datamanager_predicate
    def graphql_input_type(_), do: :datamanager_predicate_input
  end

  defmodule Search do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          fields: [
            type: {:array, :string}
          ],
          operator: [
            type: Operator
          ],
          key: [
            type: :string
          ],
          ignore_case: [
            type: :boolean
          ],
          ignore_accent: [
            type: :boolean
          ]
        ]
      ]

    def graphql_type(_), do: :datamanager_search
    def graphql_input_type(_), do: :datamanager_search_input
  end

  defmodule Type do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          take: [
            type: :integer
          ],
          skip: [
            type: :integer
          ],
          requires_counts: [
            type: :boolean
          ],
          sorted: [
            type: {:array, Sort}
          ],
          where: [
            type: {:array, Predicate}
          ],
          search: [
            type: {:array, Search}
          ],
          params: [
            type: :map
          ]
        ]
      ]

    def graphql_type(_), do: :datamanager
    def graphql_input_type(_), do: :datamanager_input
  end
end
