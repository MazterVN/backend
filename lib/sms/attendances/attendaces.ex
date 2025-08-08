defmodule AttendanceApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource AttendanceApp.Resources.StudentAttendance
    resource AttendanceApp.Resources.StudentAttendance.Version
  end
end
