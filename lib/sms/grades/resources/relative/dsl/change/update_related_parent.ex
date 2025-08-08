defmodule GradeApp.Resources.Relative.Dsl.Change.UpdateRelatedParent do
  use Ash.Resource.Change

  @spec change(Ash.Changeset.t(), any(), any()) :: Ash.Changeset.t()
  def change(changeset, _opts, %{actor: _actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      relatives = Ash.Changeset.get_argument(changeset, :relatives)
      name_join = relatives |> Enum.map(& &1["name"]) |> Enum.join(", ")

      Ash.Changeset.change_attribute(changeset, :name, name_join)
    end)
  end
end
