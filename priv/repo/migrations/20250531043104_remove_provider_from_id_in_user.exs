defmodule Sms.Repo.Migrations.RemoveProviderFromIdInUser do
  use Ecto.Migration

  def change do
    execute """
    UPDATE users
    SET id = regexp_replace(id, '^(auth0|email|apple|google-oauth2)\\|', '', 'g');
    """
  end

  def down do
  end
end
