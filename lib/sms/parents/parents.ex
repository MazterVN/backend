defmodule ParentApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource ParentApp.Resources.Parent
  end

  authorization do
    authorize :always
  end
end
