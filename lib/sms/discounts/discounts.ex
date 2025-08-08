defmodule DiscountApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource DiscountApp.Resources.Discount
    resource DiscountApp.Resources.StudentServiceDiscount
  end
end
