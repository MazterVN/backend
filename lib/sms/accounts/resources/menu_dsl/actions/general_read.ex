defmodule AccountApp.Resources.Menu.Dsl.Actions.AllRead do
  defmodule Preparations.FilterByActorPermissions do
    alias AccountApp.Resources.Permission
    alias Sms.Util
    alias Ash.Query
    require Ash.Query
    use Ash.Resource.Preparation
    @impl true
    def prepare(query, _opts, context) do
      with %{permissions: permissions, super_user: super_user, active: active} <-
             Util.context_actor(context),
           permission_keys when not (super_user and active) <- actor_permissions(permissions) do
        query
        |> Query.filter(permission_key in ^permission_keys)
      else
        _ -> query
      end
    end

    @spec actor_permissions([Permission.t()]) :: [String.t()]
    defp actor_permissions(permissions) do
      permissions
      |> Enum.filter(&(&1.resource == :menus))
      |> Enum.map(&"#{Atom.to_string(&1.resource)}:#{&1.action}")
    end
  end
end
