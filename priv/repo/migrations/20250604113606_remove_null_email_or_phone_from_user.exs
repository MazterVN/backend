defmodule Sms.Repo.Migrations.RemoveNullEmailOrPhoneFromUser do
  use Ecto.Migration

  def up do
    execute "DELETE FROM users WHERE email_or_phone IS NULL"
  end

  def down do
  end
end
