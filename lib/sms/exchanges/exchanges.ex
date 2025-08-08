defmodule ExchangeApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource ExchangeApp.Resources.Currency
    resource ExchangeApp.Resources.CurrencyBase
    resource ExchangeApp.Resources.CurrencyRate
  end
end
