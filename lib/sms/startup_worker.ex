defmodule Sms.StartUpWorker do
  alias Ash.Changeset
  alias VersionApp.Resources.Version
  use GenServer

  def start_link(_) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  def init(:ok) do
    run_migration()
    run_seed()
    notify_startup_release(Application.get_env(:sms, :env))
    {:ok, %{}}
  end

  def run_seed() do
    actor = Sms.actor()
    SmsApp.Resources.LocalizedType.seed_type(actor: actor)
  end

  defp run_migration() do
    Sms.Release.migrate()
  end

  defp notify_startup_release(:prod) do
    actor = Sms.actor()
    container_image = Application.get_env(:sms, :container_image)
    release = String.split(container_image, ":") |> List.last()

    input = %{
      draft: false,
      platform: :backend_api,
      app_name: "sms_app",
      version: release,
      changes: """
      * Features:*
      - Add `book_id` to export student list
      *Pending:*
      - No pending tasks
      *Bug Fixes:*
      - No bug fixes
      """
    }

    Version
    |> Changeset.for_action(:create_upsert, input)
    |> Ash.create!(actor: actor)
  end

  defp notify_startup_release(_), do: :ok
end
