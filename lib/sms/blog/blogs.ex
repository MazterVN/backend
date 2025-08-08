defmodule BlogApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource BlogApp.Resources.Post
    resource BlogApp.Resources.Comment
  end

  authorization do
    authorize :always
  end
end
