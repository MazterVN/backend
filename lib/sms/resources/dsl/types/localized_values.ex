defmodule Sms.Resources.Dsl.Types.LocalizedValues do
  use Ash.Type.NewType,
    subtype_of: :map,
    constraints: [
      fields: [
        text: [
          type: :string,
          allow_nil?: false
        ],
        value: [
          type: :atom,
          allow_nil?: false
        ]
      ]
    ]

  use AshGraphql.Type
  @impl true
  def graphql_type(_), do: :localized_value
  @impl true
  def graphql_input_type(_), do: :localized_value_input
end
