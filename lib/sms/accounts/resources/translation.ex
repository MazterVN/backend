defmodule Resources.Translation do
  use Ash.Resource,
    data_layer: :embedded,
    extensions: [AshGraphql.Resource]

  graphql do
    type :translation
  end

  attributes do
    for language_code <- ~w(en km th vi)a do
      attribute language_code, :string
    end
  end
end
