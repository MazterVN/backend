defmodule Sms.Repo.Migrations.LowercaseTypeInParent do
  use Ecto.Migration

  def up do
    execute "UPDATE parents SET type = lower(type)"
  end

  def down do
    execute "UPDATE parents SET type = upper(type)"
  end
end
