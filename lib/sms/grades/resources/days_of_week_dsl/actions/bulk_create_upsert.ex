defmodule GradeApp.Resources.DaysOfWeek.Dsl.Actions.BulkCreateUpsert do
  defmodule Manual do
    alias Ash.Query
    require Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.DaysOfWeek
    alias Ash.Changeset
    use Ash.Resource.ManualCreate

    def create(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      days_of_weeks =
        changeset
        |> Changeset.get_argument(:days_of_weeks)
        |> Enum.map(&Map.put(&1, :master_id, master_id))

      {:ok, [head | _]} =
        Sms.AshActionUtil.bulk_create_upsert(DaysOfWeek, days_of_weeks,
          actor: actor,
          remove_based_query: Query.filter(DaysOfWeek, master_id == ^master_id)
        )

      {:ok, head}
    end
  end

  defmodule Changes.UnsetManagedRelationship do
    use Ash.Resource.Change

    def change(changeset, _opts, _context) do
      changeset
      # Prevent running default `create` action by managed relationship
      |> Map.put(:relationships, %{})
    end
  end

  defmodule Changes.AssignSortOrder do
    alias Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.DaysOfWeek
    alias Ash.Changeset
    use Ash.Resource.Change

    def change(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      case Ash.exists?(Query.filter(DaysOfWeek, master_id == ^master_id), actor: actor) do
        true ->
          changeset

        _ ->
          max_sort = Ash.max!(DaysOfWeek, :sort_order, actor: actor)

          days_of_weeks =
            changeset
            |> Changeset.get_argument(:days_of_weeks)
            |> Enum.map(&Map.put(&1, :sort_order, max_sort + 1))

          Changeset.set_argument(changeset, :days_of_weeks, days_of_weeks)
      end
    end
  end
end
