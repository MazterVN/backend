defmodule AccountApp.Resources.User.Action do
  alias AccountApp.Resources.User.ActionImpl
  # Update
  #
  defdelegate assign_student(changeset, context), to: ActionImpl
end
