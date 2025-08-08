defmodule GradeApp.Resources.StudyYear.ChangeParent do
  use Ash.Resource.Change

  def change(changeset, _opts, %{actor: actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      max_sort = Ash.max!(GradeApp.Resources.StudyYear, :sort_order, actor: actor)

      Ash.Changeset.change_attribute(changeset, :sort_order, max_sort + 1)
    end)
  end
end
