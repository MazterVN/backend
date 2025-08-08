defmodule AccountApp.Resources.Menu.Dsl.Actions.CreateUpdate do
  defmodule Changes.CreateActivePathsKey do
    alias Ash.Changeset
    use Ash.Resource.Change
    @impl true
    def change(changeset, _opts, _context) do
      active_paths = Changeset.get_attribute(changeset, :active_paths) || []

      key =
        active_paths
        |> Enum.map(& &1.path)
        |> Enum.sort()
        |> Enum.join(",")

      key =
        case key do
          "" -> "/"
          _ -> key
        end

      Changeset.change_attributes(changeset, %{active_paths_key: key})
    end
  end
end
