defmodule Sms.Resources.Dsl.Types.EnrollmentStruct do
  use Ash.Type.NewType,
    subtype_of: :union,
    constraints: [
      types: [
        foo: [
          type: :struct,
          constraints: [instance_of: Sms.Resources.Embedded.Attachment]
        ]
      ]
    ]

  use AshGraphql.Type
  @impl true
  def graphql_type(_), do: :enrollment_struct
  @impl true
  def graphql_input_type(_), do: :enrollment_struct_input
  @impl true
  def graphql_unnested_unions(_) do
    [:foo]
  end
end
