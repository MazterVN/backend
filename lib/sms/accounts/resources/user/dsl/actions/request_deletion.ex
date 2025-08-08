defmodule AccountApp.Resources.User.Dsl.Actions.RequestDeletion do
  defmodule Changes.AssignDeletionInformation do
    alias Ash.Changeset
    use Ash.Resource.Change
    use Gettext, backend: SmsWeb.Gettext
    @impl true
    def change(changeset, _opts, _context) do
      scheduled_at =
        Timex.now()
        |> Timex.shift(days: 5)

      changeset =
        changeset
        |> Changeset.change_attribute(:deletion_scheduled_at, scheduled_at)
        |> Changeset.change_attribute(
          :deletion_request_count,
          changeset.data.deletion_request_count + 1
        )

      changeset =
        if(changeset.data.deletion_request_count >= 3) do
          message = gettext("deletion-request-limit")

          changeset
          |> Changeset.add_error(message)
        else
          changeset
        end

      changeset
    end
  end
end
