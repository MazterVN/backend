defmodule AddressApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource AddressApp.Resources.Province
    resource AddressApp.Resources.District
    resource AddressApp.Resources.Commune
    resource AddressApp.Resources.Village
  end

  authorization do
    authorize :always
  end
end
