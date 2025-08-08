defmodule Sms.Repo.Migrations.FixS3PicturePrefixOnUsers do
  use Ecto.Migration

  def up do
    execute(
      "UPDATE users SET s3_picture = CONCAT('s3://', s3_picture) WHERE s3_picture IS NOT NULL"
    )
  end

  def down do
  end
end
