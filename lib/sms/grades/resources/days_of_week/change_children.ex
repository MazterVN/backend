defmodule GradeApp.Resources.DaysOfWeek.ChangeChildren do
  use Ash.Resource.Change

  def change(changeset, _opts, %{actor: actor} = _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      args = Ash.Changeset.get_argument(changeset, :days_of_weeks)
      max_sort = Ash.max!(GradeApp.Resources.DaysOfWeek, :sort_order, actor: actor)
      args = Enum.map(args, &Map.put(&1, "sort_order", max_sort + 1))

      Ash.Changeset.manage_relationship(changeset, :days_of_weeks, args, type: :direct_control)
    end)
  end
end
