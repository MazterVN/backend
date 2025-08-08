defmodule Sms.Resources.Dsl.Actions.Changes.UnsetManagedRelationship do
  use Ash.Resource.Change

  def change(changeset, _opts, _context) do
    changeset
    |> Map.put(:relationships, %{})
  end
end
