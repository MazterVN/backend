defmodule AccountApp.Resources.Types.ActiveMenuPathOp do
  use Ash.Type.Enum, values: [:eq, :contains]

  def graphql_type(_), do: :active_menu_path_op
  def graphql_input_type(_), do: :active_menu_path_op_input
end
