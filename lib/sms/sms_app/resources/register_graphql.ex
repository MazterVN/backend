defmodule SmsApp.Resources.RegisterGraphQL do
  use Ash.Resource,
    domain: nil,
    data_layer: Ash.DataLayer.Ets,
    extensions: [AshGraphql.Resource],
    validate_domain_inclusion?: false

  alias Sms.Util
  alias Sms.Resources.Dsl.Types.LocalizedValues
  alias Sms.Resources.Dsl.Arguments.Datamanager

  graphql do
    type :register_graphqls

    queries do
      list :list_register_graphqls, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read]

    read :list do
      argument :datamanager, Datamanager.Type

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end
  end

  attributes do
    uuid_primary_key :id
    attribute :parent_type_localized_values, {:array, LocalizedValues}, public?: true
    attribute :sort, Datamanager.Sort, public?: true
    attribute :sort_direction, Datamanager.SortDirection, public?: true
    attribute :any_type, Datamanager.AnyType, public?: true
    attribute :predicate, Datamanager.Predicate, public?: true
    attribute :condition, Datamanager.Condition, public?: true
    attribute :operator, Datamanager.Operator, public?: true
    attribute :search, Datamanager.Search, public?: true
    attribute :attachments, {:array, Sms.Resources.Types.Attachment}, public?: true

    attribute :active_menu_path, AccountApp.Resources.Menu.Dsl.Arguments.ActiveMenuPath,
      public?: true

    attribute :menu_permission, AccountApp.Resources.Menu.Dsl.Arguments.MenuPermission,
      public?: true

    attribute :enrollment_student_draft,
              Util.to_ash_type(StudentApp.Resources.EnrollmentStudentDraft),
              public?: true

    attribute :enrollment_address_draft,
              Util.to_ash_type(StudentApp.Resources.EnrollmentAddressDraft),
              public?: true

    attribute :enrollment_parent_draft,
              Util.to_ash_type(StudentApp.Resources.EnrollmentParentDraft),
              public?: true
  end
end
