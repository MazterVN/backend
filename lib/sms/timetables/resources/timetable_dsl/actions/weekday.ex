defmodule TimetableApp.Resources.Timetable.Dsl.Actions.WeekDay do
  require Ash.Query
  alias Sms.Util
  alias TimetableApp.Resources.Timetable
  alias GradeApp.Resources.DaysOfWeek
  alias Ash.Query
  use Ash.Resource.Actions.Implementation

  def run(input, _opts, context) do
    id = Ash.ActionInput.get_argument(input, :id)
    actor = Util.context_actor(context)
    {:ok, weekday(id, actor)}
  end

  @spec weekday(String.t(), map()) :: integer()
  defp weekday(id, actor) do
    days_of_week =
      DaysOfWeek
      |> Query.select([:sort_order])

    Timetable
    |> Query.filter(id == ^id)
    |> Query.select([:id])
    |> Query.load(days_of_week: days_of_week)
    |> Ash.read_one!(actor: actor)
    |> case do
      %{days_of_week: %{sort_order: sort_order}} -> sort_order
      _ -> 0
    end
  end
end
