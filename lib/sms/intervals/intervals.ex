defmodule IntervalApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource IntervalApp.Resources.SubscriptionInterval
    resource IntervalApp.Resources.InvoiceInterval
  end
end
