defmodule EmployeeApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource EmployeeApp.Resources.Employee
    resource EmployeeApp.Resources.Employee.Version
  end

  authorization do
    authorize :always
  end
end
