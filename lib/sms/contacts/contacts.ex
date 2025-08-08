defmodule ContactApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource ContactApp.Resources.Contact
  end

  authorization do
    authorize :always
  end
end
