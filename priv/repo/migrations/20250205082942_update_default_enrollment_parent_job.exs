defmodule Sms.Repo.Migrations.UpdateDefaultEnrollmentParentJob do
  use Ecto.Migration

  def up do
    execute("UPDATE enrollment_parent_drafts SET job = 'unknown'")
  end

  def down do
  end
end
