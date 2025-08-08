defmodule AccountApp.Resources.User.Dsl.Actions.CancelDeletion do
  defmodule Changes.RemoveDeletionScheduledAt do
    alias Ash.Changeset
    use Ash.Resource.Change
    @impl true
    def change(changeset, _opts, _context) do
      changeset
      |> Changeset.change_attribute(:deletion_scheduled_at, nil)
    end
  end
end
