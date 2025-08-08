defmodule FeatureApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource FeatureApp.Resources.Feature
    resource FeatureApp.Resources.FeatureRole
    resource FeatureApp.Resources.UserFeatureRole
  end
end
