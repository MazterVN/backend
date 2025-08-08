defmodule VerifyDbBackupApp.Resources.VerifyDbBackup do
  use Ash.Resource,
    domain: VerifyDbBackupApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshOban]

  postgres do
    table "verify_db_backups"
    repo Sms.Repo
  end

  oban do
    domain VerifyDbBackupApp.Api

    scheduled_actions do
      schedule :process, "@daily" do
        action :create_job
        queue :default

        worker_module_name VerifyDbBackupApp.Resources.VerifyDbBackup.AshOban.ActionWorker.Process
      end
    end
  end

  code_interface do
    define :create
  end

  actions do
    default_accept :*

    defaults [:read, :create]

    action :create_job, :boolean do
      run fn input, context ->
        __MODULE__.create(%{})
        {:ok, true}
      end
    end
  end

  attributes do
    uuid_primary_key :id, public?: true

    attribute :daily_timestamps, :utc_datetime,
      public?: true,
      default: &DateTime.utc_now/0

    timestamps(public?: true)
  end
end
