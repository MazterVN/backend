defmodule TimetableApp.Resources.Timetable.Dsl.Actions.BulkCreateUpsert do
  defmodule Manual do
    alias TimetableApp.Resources.Timetable
    alias Ash.Query
    require Ash.Query
    alias Sms.Util
    alias Ash.Changeset
    use Ash.Resource.ManualCreate

    def create(changeset, _opts, context) do
      actor = Util.context_actor(context)
      subject_grouping_id = Changeset.get_attribute(changeset, :subject_grouping_id)
      service_detail_id = Changeset.get_attribute(changeset, :service_detail_id)

      items =
        changeset
        |> Changeset.get_argument(:timetables)

      {:ok, [head | _]} =
        Sms.AshActionUtil.bulk_create_upsert(Timetable, items,
          actor: actor,
          remove_based_query:
            Query.filter(
              Timetable,
              subject_grouping_id == ^subject_grouping_id and
                service_detail_id == ^service_detail_id
            )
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
end
