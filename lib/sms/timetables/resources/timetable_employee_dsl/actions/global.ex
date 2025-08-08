defmodule TimetableApp.Resources.TimetableEmployee.Dsl.Actions.Global do
  defmodule Changes.ValidateUnique do
    alias TimetableApp.Resources.TimetableEmployee
    alias Sms.Util
    alias Ash.Query
    alias Ash.Changeset
    use Ash.Resource.Change
    alias TimetableApp.Resources.TimetableEmployee.Timetable, as: TimetableEmployeeTimetable

    def change(changeset, _opts, context) do
      case should_validate?(changeset, context) do
        true -> validate_creation(changeset, context)
        false -> changeset
      end
    end

    defp should_validate?(changeset, context) do
      actor = Util.context_actor(context)
      id = Changeset.get_attribute(changeset, :id)

      TimetableEmployee
      |> Query.filter(id == ^id)
      |> Ash.exists?(actor: actor)
      |> then(&(!&1))
    end

    defp validate_creation(changeset, context) do
      actor = Util.context_actor(context)
      employee_id = Changeset.get_attribute(changeset, :employee_id)

      timetable_ids =
        changeset
        |> Changeset.get_argument(:timetable_employee_timetables)
        |> Enum.map(fn
          %{timetable_id: id} -> id
          %{"timetable_id" => id} -> id
        end)

      TimetableEmployeeTimetable
      |> Query.filter(
        timetable_id in ^timetable_ids and timetable_employee.employee_id == ^employee_id
      )
      |> Query.limit(1)
      |> Ash.exists?(actor: actor)
      |> case do
        false ->
          changeset

        _ ->
          Changeset.add_error(changeset, "already exists")
      end
    end
  end
end
