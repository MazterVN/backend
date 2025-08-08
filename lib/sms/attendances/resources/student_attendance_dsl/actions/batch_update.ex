defmodule AttendanceApp.Resources.StudentAttendance.Dsl.Actions.BatchUpdate do
  # Aliases
  alias Ash.Changeset
  alias AttendanceApp.Resources.StudentAttendance
  alias Sms.Util

  use Ash.Resource.Actions.Implementation

  def run(input, _opts, context) do
    try do
      student_attendances = Ash.ActionInput.get_argument(input, :student_attendances)
      actor = Util.context_actor(context)
      Enum.each(student_attendances, &update_student_attendance(&1, actor))
      {:ok, true}
    rescue
      e ->
        {:error, e}
    end
  end

  defp update_student_attendance(params, actor) do
    initial = Ash.get!(StudentAttendance, params.id, actor: actor)
    changeset = Changeset.for_action(initial, :update_related, params, actor: actor)
    Ash.update(changeset)
  end
end
