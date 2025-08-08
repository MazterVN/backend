defmodule TimetableApp.Resources.TimetableEmployee do
  use Ash.Resource,
    domain: TimetableApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ]

  postgres do
    table "timetable_employees"
    repo Sms.Repo
  end

  graphql do
    type :timetable_employees

    queries do
      list :list_timetable_employees, :list
      get :edit_timetable_employee, :edit
    end

    mutations do
      create :create_related_upsert_timetable_employee, :create_related_upsert
    end
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      public?: true,
      domain: AccountApp.Api,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:timetable_teacher_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    create :create_related do
      argument :timetable_employee_timetables, {:array, :map}, allow_nil?: false
      change manage_relationship(:timetable_employee_timetables, type: :direct_control)
    end

    update :update_related do
      argument :timetable_employee_timetables, {:array, :map}, allow_nil?: false
      change manage_relationship(:timetable_employee_timetables, type: :direct_control)
    end

    create :create_related_upsert do
      upsert? true
      argument :timetable_employee_timetables, {:array, :map}, allow_nil?: false
      change manage_relationship(:timetable_employee_timetables, type: :direct_control)
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      prepare build(load: [:timetable_employee_timetables])
      get? true
      get_by :id
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  changes do
    change __MODULE__.Dsl.Actions.Global.Changes.ValidateUnique,
      only_when_valid?: true,
      on: :create
  end

  attributes do
    uuid_primary_key :id, writable?: true, public?: true

    attribute :type, __MODULE__.Dsl.Attributes.Type do
      default :default
      allow_nil? false
      public? true
    end

    attribute :start_date, :date, public?: true
    attribute :end_date, :date, public?: true

    timestamps(public?: true)
  end

  relationships do
    many_to_many :timetables, TimetableApp.Resources.Timetable do
      through TimetableApp.Resources.TimetableEmployee.Timetable
      source_attribute_on_join_resource :timetable_employee_id
      destination_attribute_on_join_resource :timetable_id
      public? true
    end

    has_many :timetable_employee_timetables, TimetableApp.Resources.TimetableEmployee.Timetable do
      public? true
    end

    belongs_to :employee, EmployeeApp.Resources.Employee do
      public? true
      allow_nil? false
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :timetable_employee_type
      public? true
    end
  end

  calculations do
    calculate :subject_grouping_detail_id, :string, expr(timetables.subject_grouping_detail_id),
      public?: true

    calculate :localized_type, :string do
      calculation expr(i18n_type.name_localized)
      public? true
    end
  end
end
