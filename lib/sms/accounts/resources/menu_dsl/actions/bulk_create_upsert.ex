defmodule AccountApp.Resources.Menu.Dsl.Actions.CreateRelatedUpsert do
  defmodule Manual do
    alias AccountApp.Resources.Menu
    alias Ash.Query
    require Ash.Query
    alias Sms.Util
    alias Ash.Changeset
    use Ash.Resource.ManualCreate

    def create(changeset, _opts, context) do
      actor = Util.context_actor(context)

      menus =
        changeset
        |> Changeset.get_argument(:menus)

      {:ok, [head | _]} =
        Sms.AshActionUtil.bulk_create_upsert(Menu, menus,
          actor: actor,
          remove_based_query: Query.filter(Menu, is_nil(menu_id))
        )

      {:ok, head}
    end
  end
end
