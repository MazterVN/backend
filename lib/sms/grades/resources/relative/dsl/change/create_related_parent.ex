defmodule GradeApp.Resources.Relative.Dsl.Change.CreateRelatedParent do
  use Ash.Resource.Change

  @spec change(Ash.Changeset.t(), any(), any()) :: Ash.Changeset.t()
  def change(changeset, _opts, %{actor: actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      relatives = Ash.Changeset.get_argument(changeset, :relatives)
      name_join = relatives |> Enum.map(& &1["name"]) |> Enum.join(", ")
      max_sort = Ash.max!(GradeApp.Resources.Relative, :sort_order, actor: actor) || 0

      Ash.Changeset.change_attributes(changeset, %{sort_order: max_sort + 1, name: name_join})
    end)
  end
end
