defmodule CMSApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource CMSApp.Resources.Page
    resource CMSApp.Resources.Page.Version
    resource CMSApp.Resources.Blog
    resource CMSApp.Resources.Blog.Version
  end

  authorization do
    authorize :always
  end
end
