defmodule TimetableApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource TimetableApp.Resources.Timetable
    resource TimetableApp.Resources.Timetable.Version
    resource TimetableApp.Resources.TimetableEmployee
    resource TimetableApp.Resources.TimetableEmployee.Version
    resource TimetableApp.Resources.TimetableEmployee.Timetable
    resource TimetableApp.Resources.TimetableEmployee.Timetable.Version
  end
end
