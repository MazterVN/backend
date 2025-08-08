defmodule Sms.Repo.Migrations.CreateFullName do
  use Ecto.Migration

  def up do
    execute "UPDATE users SET full_name = CONCAT(first_name, ' ', last_name)"
  end

  def down do
  end
end
