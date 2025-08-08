defmodule GradeApp.Resources.ScoreType.Dsl.Actions.BulkCreateUpsert do
  defmodule Manual do
    alias Ash.Query
    require Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.ScoreType
    alias Ash.Changeset
    use Ash.Resource.ManualCreate

    def create(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      score_types =
        changeset
        |> Changeset.get_argument(:score_types)
        |> Enum.map(&Map.put(&1, :master_id, master_id))

      {:ok, [head | _]} =
        Sms.AshActionUtil.bulk_create_upsert(ScoreType, score_types,
          actor: actor,
          remove_based_query: Query.filter(ScoreType, master_id == ^master_id)
        )

      {:ok, head}
    end
  end

  defmodule Changes.AssignSortOrder do
    alias Ash.Query
    alias Sms.Util
    alias GradeApp.Resources.ScoreType
    alias Ash.Changeset
    use Ash.Resource.Change

    def change(changeset, _opts, context) do
      actor = Util.context_actor(context)
      master_id = Changeset.get_attribute(changeset, :master_id)

      case Ash.exists?(Query.filter(ScoreType, master_id == ^master_id), actor: actor) do
        true ->
          changeset

        _ ->
          max_sort = Ash.max!(ScoreType, :sort_order, actor: actor)

          score_types =
            changeset
            |> Changeset.get_argument(:score_types)
            |> Enum.map(&Map.put(&1, :sort_order, max_sort + 1))

          Changeset.set_argument(changeset, :score_types, score_types)
      end
    end
  end
end
