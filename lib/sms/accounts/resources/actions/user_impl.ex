defmodule AccountApp.Resources.User.ActionImpl do
  alias AccountApp.Resources.User
  use Gettext, backend: SmsWeb.Gettext
  # Update
  ##
  def assign_student(changeset, _context) do
    student_id = Ash.Changeset.get_argument(changeset, :student_id)
    message = gettext("student-id-taken")

    User.get_by_student(student_id)
    |> case do
      {:ok, _} ->
        Ash.Changeset.add_error(changeset, [message])

      {:error, _} ->
        default_role_id = Application.get_env(:sms, :defalt_student_role_id)

        user_roles = [
          %{
            role_id: default_role_id,
            is_default: true
          }
        ]

        params = %{
          active: true,
          student_id: student_id
        }

        Ash.Changeset.set_argument(changeset, :user_roles, user_roles)
        |> Ash.Changeset.change_attributes(params)
    end
  end
end
