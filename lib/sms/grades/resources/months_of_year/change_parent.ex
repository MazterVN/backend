defmodule GradeApp.Resources.MonthsOfYear.ChangeParent do
  use Ash.Resource.Change

  @spec change(Ash.Changeset.t(), any(), any()) :: Ash.Changeset.t()
  def change(changeset, _opts, %{actor: actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      max_sort = Ash.max!(GradeApp.Resources.MonthsOfYear, :sort_order, actor: actor)

      Ash.Changeset.change_attribute(changeset, :sort_order, max_sort + 1)
    end)
  end
end
