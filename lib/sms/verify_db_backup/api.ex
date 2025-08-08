defmodule VerifyDbBackupApp.Api do
  use Ash.Domain

  resources do
    resource VerifyDbBackupApp.Resources.VerifyDbBackup
  end
end
