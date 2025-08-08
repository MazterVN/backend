defmodule Sms.Repo.Migrations.ResetSemesterGradeScore do
  use Ecto.Migration

  def up do
    execute("DELETE FROM semester_grade_scores")
  end

  def down do
  end
end
