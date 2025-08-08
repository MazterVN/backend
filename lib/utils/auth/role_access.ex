defmodule Sms.RoleAccess do
  use Ash.Policy.SimpleCheck
  alias Sms.Util
  alias AccountApp.Resources.User

  # This is used when logging a breakdown of how a policy is applied - see Logging below.
  def describe(_) do
    "actor is not allowed"
  end

  # The context here may have a changeset, query, resource, and api module, depending
  # on the action being run.
  # `match?` should return true or false, and answer the statement being posed in the description,
  # i.e "is the actor old enough?"
  def match?(
        %User{active: active_user, super_user: super_user} = actor,
        %{resource: resource, action: %{name: name}} = authorizer,
        _opts
      ) do
    table =
      case authorizer do
        %{context: %{data_layer: %{table: table}}} ->
          table

        _ ->
          nil
      end

    resource =
      if(table, do: table, else: pg_or_ets_table(resource))
      |> Util.to_atom!()

    %User{permissions: permissions} = actor

    # IO.inspect(permissions,
    #   label: "permission--------------------------------------------",
    #   limit: :infinity
    # )

    normal_user =
      case active_user && not super_user && not is_map(permissions) do
        true ->
          permissions
          |> Enum.any?(&(&1.resource == resource && String.to_atom(&1.action) == name))

        _ ->
          false
      end

    # IO.inspect({name, resource}, label: "name, resource-----------------------------")
    # IO.inspect(normal_user, label: "normal user-----------------------------")

    if(active_user && super_user, do: true, else: normal_user)
  end

  def match?(_, _, _), do: false

  defp pg_or_ets_table(resource) do
    case AshPostgres.DataLayer.Info.table(resource) do
      nil -> Ash.DataLayer.Ets.Info.table(resource)
      pg_table -> pg_table
    end
  end
end
