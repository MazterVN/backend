defmodule AccountApp.Resources.ActiveMenuPath do
  use Ash.Resource,
    data_layer: :embedded,
    extensions: [AshGraphql.Resource]

  graphql do
    type :active_menu_path
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :op, AccountApp.Resources.Types.ActiveMenuPathOp, public?: true
    attribute :path, :string, allow_nil?: false, public?: true
  end
end
