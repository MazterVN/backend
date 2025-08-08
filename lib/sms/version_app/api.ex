defmodule VersionApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource VersionApp.Resources.Version
  end

  authorization do
    authorize :always
  end
end
