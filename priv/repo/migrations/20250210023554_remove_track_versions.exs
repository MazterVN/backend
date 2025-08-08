defmodule Sms.Repo.Migrations.RemoveTrackVersions do
  use Ecto.Migration

  def up do
    drop_if_exists table("track_versions")
  end

  def down do
  end
end
