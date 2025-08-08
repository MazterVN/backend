defmodule AccountApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource AccountApp.Resources.User
    resource AccountApp.Resources.Role
    resource AccountApp.Resources.UserRole
    resource AccountApp.Resources.Permission
    resource AccountApp.Resources.RolePermission
    resource AccountApp.Resources.Menu
    resource AccountApp.Resources.Menu.Version
    resource AccountApp.Resources.MenuPermission
  end

  authorization do
    authorize :always
  end
end
