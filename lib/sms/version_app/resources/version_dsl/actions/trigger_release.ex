defmodule VersionApp.Resources.Version.Dsl.Actions.TriggerRelease do
  defmodule Changes.Index do
    alias Ash.Changeset
    use Ash.Resource.Change

    def change(changeset, _opts, _context) do
      platform = Changeset.get_data(changeset, :platform)
      app_name = Changeset.get_data(changeset, :app_name)
      version = Changeset.get_data(changeset, :version)
      changes = Changeset.get_data(changeset, :changes)
      # Markdown message
      release_message = """
        New release for *#{app_name}* on *#{platform}*: *#{version}*
        *Changes:*
        #{changes}
      """

      Sms.Telegram.CloudWareNotifierBot.send_message(release_message)

      changeset
      |> Changeset.change_attribute(:released, Timex.now())
    end
  end
end
