defmodule GradeApp.Resources.GradeLevel.Dsl.Actions.BulkCreateUpsert do
  defmodule Manual do
    alias Ash.Query
    require Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.GradeLevel
    alias Ash.Changeset
    use Ash.Resource.ManualCreate

    def create(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      grade_levels =
        changeset
        |> Changeset.get_argument(:grade_levels)
        |> Enum.map(&Map.put(&1, :master_id, master_id))

      {:ok, [head | _]} =
        Sms.AshActionUtil.bulk_create_upsert(GradeLevel, grade_levels,
          actor: actor,
          remove_based_query: Query.filter(GradeLevel, master_id == ^master_id)
        )

      {:ok, head}
    end
  end

  defmodule Changes.AssignSortOrder do
    alias Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.GradeLevel
    alias Ash.Changeset
    use Ash.Resource.Change

    def change(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      case Ash.exists?(Query.filter(GradeLevel, master_id == ^master_id), actor: actor) do
        true ->
          changeset

        _ ->
          max_sort = Ash.max!(GradeLevel, :sort_order, actor: actor)

          grade_levels =
            changeset
            |> Changeset.get_argument(:grade_levels)
            |> Enum.map(&Map.put(&1, :sort_order, max_sort + 1))

          Changeset.set_argument(changeset, :grade_levels, grade_levels)
      end
    end
  end
end
