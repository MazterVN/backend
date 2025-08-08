defmodule SmsWeb.GraphqlSchema do
  use Absinthe.Schema
  import_types(SmsWeb.Schema.Scalars.AnyType)

  import_types Absinthe.Plug.Types

  @domains [
    StudentApp.Api,
    GradeApp.Api,
    GradeScoreApp.Api,
    ServiceApp.Api,
    ParentApp.Api,
    AccountApp.Api,
    AddressApp.Api,
    ExchangeApp.Api,
    DiscountApp.Api,
    IntervalApp.Api,
    MediaApp.Api,
    EmployeeApp.Api,
    TimetableApp.Api,
    AttendanceApp.Api,
    BuildingApp.Api,
    BlogApp.Api,
    CMSApp.Api,
    ContactApp.Api,
    SmsApp.Api,
    VersionApp.Api
  ]

  use AshGraphql, domains: @domains

  # The query and mutation blocks is where you can add custom absinthe code
  query do
  end

  mutation do
  end

  enum :action_group do
    value(:read, description: "Read")
    value(:write, description: "Write")
  end

  enum :action do
    value(:create, description: "Create")
    value(:read, description: "Read")
    value(:update, description: "Update")
    value(:destroy, description: "Destroy")
    value(:fullaccess, description: "Full access")
  end
end
