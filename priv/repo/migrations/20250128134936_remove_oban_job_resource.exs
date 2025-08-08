defmodule Sms.Repo.Migrations.RemoveObanJobResource do
  use Ecto.Migration

  def up do
    execute("DELETE FROM permissions WHERE resource = 'oban_student_profile_downloads'")
  end

  def down do
  end
end
