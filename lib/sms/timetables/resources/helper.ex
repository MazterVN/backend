defmodule TimetableApp.Resources.Helper do
  def timetable_after_action(query, %Ash.Resource.Preparation.Context{} = _context) do
    Ash.Query.after_action(query, &timetable_after_action/2)
  end

  def timetable_after_action(_query, records) do
    records =
      Enum.map(records, fn record ->
        days_of_week_name = Map.get(record, :days_of_week_name)
        Map.put(record, :days_of_week_order, days_of_week_name)
      end)

    {:ok, records}
  end
end
