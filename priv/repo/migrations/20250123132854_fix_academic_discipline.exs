defmodule Sms.Repo.Migrations.FixAcademicDiscipline do
  use Ecto.Migration

  def up do
    execute(
      "UPDATE enrollment_setting_destinations SET academic_discipline = 'other' WHERE academic_discipline = ''"
    )
  end

  def down do
  end
end
