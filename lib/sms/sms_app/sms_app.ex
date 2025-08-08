defmodule SmsApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource SmsApp.Resources.RegisterGraphQL
    resource SmsApp.Resources.LocalizedType
  end

  authorization do
    authorize :always
  end
end
