defmodule GradeApp.Resources.Relative.Dsl.Change.CreateRelatedChildren do
  use Ash.Resource.Change

  def change(changeset, _opts, %{actor: actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      args = Ash.Changeset.get_argument(changeset, :relatives)
      max_sort = Ash.max!(GradeApp.Resources.Relative, :sort_order, actor: actor) || 0
      args = Enum.map(args, &Map.put(&1, "sort_order", max_sort + 1))

      Ash.Changeset.manage_relationship(changeset, :relatives, args, type: :direct_control)
    end)
  end
end
