defmodule TimetableApp.Resources.Timetable do
  require Ash.Sort

  use Ash.Resource,
    domain: TimetableApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "timetables"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"

    references do
      reference :days_of_week, on_update: :update
      reference :subject_grouping_detail, on_update: :update
      reference :subject_grouping, on_update: :update
      reference :service_detail, on_update: :update
    end
  end

  identities do
    identity :unique,
             [
               :start_time,
               :end_time,
               :days_of_week_id,
               :subject_grouping_id,
               :service_detail_id,
               :subject_grouping_detail_id
             ],
             where: expr(is_nil(archived_at))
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:timetable_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :timetables

    queries do
      list :list_timetables, :list
      read_one :get_timetable_as_table, :get_as_table
    end

    mutations do
      create :bulk_create_upsert_timetable, :bulk_create_upsert
    end
  end

  code_interface do
    define :create, action: :create
    define :weekday, action: :weekday, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :get_as_table do
      argument :subject_grouping_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      prepare __MODULE__.Dsl.Actions.GetAsTable.Preparations.Index
    end

    action :weekday, :integer do
      argument :id, :uuid, allow_nil?: false
      run __MODULE__.Dsl.Actions.WeekDay
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [start_time: :asc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :read_times do
      prepare build(distinct: [:start_time, :end_time])
    end

    create :bulk_create_upsert do
      upsert? true
      accept [:subject_grouping_id, :service_detail_id]
      argument :timetables, {:array, :map}
      change manage_relationship(:timetables, type: :direct_control)
      manual __MODULE__.Dsl.Actions.BulkCreateUpsert.Manual
      change __MODULE__.Dsl.Actions.BulkCreateUpsert.Changes.UnsetManagedRelationship
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true, public?: true
    attribute :start_time, :time, public?: true
    attribute :end_time, :time, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :days_of_week, GradeApp.Resources.DaysOfWeek do
      public? true
      allow_nil? false
    end

    has_many :timetables, __MODULE__ do
      no_attributes? true
      public? true
    end

    has_many :headers, GradeApp.Resources.DaysOfWeek do
      no_attributes? true
      sort sort_order: :asc
      read_action :list_root
      public? true
    end

    has_many :times, __MODULE__ do
      no_attributes? true

      filter expr(
               subject_grouping_id == parent(subject_grouping_id) and
                 service_detail_id == parent(service_detail_id)
             )

      sort start_time: :asc, end_time: :asc
      read_action :read_times
      public? true
    end

    has_many :days, __MODULE__ do
      no_attributes? true
      filter expr(start_time == parent(start_time) and end_time == parent(end_time))

      filter expr(
               subject_grouping_id == parent(subject_grouping_id) and
                 service_detail_id == parent(service_detail_id)
             )

      sort [{Ash.Sort.expr_sort(days_of_week.sort_order), :asc}]
      public? true
    end

    belongs_to :subject_grouping, GradeScoreApp.Resources.SubjectGrouping do
      public? true
      allow_nil? false
    end

    belongs_to :service_detail, ServiceApp.Resources.ServiceDetail do
      public? true
      allow_nil? false
    end

    belongs_to :subject_grouping_detail, GradeScoreApp.Resources.SubjectGroupingDetail do
      public? true
    end

    many_to_many :timetable_employees, TimetableApp.Resources.TimetableEmployee do
      through TimetableApp.Resources.TimetableEmployee.Timetable
      source_attribute_on_join_resource :timetable_id
      destination_attribute_on_join_resource :timetable_employee_id
      public? true
    end
  end

  calculations do
    calculate :subject_calc,
              :string,
              expr(fragment("COALESCE(?, ?)", subject_grouping_detail.full_subject_calc, "-")),
              public?: true

    calculate :service_name_calc, :string, expr(service_detail.service_name.value), public?: true

    calculate :time_range, :string, expr(start_time <> " - " <> end_time), public?: true

    calculate :is_active,
              :boolean,
              expr(
                fragment(
                  "((CURRENT_TIME AT TIME ZONE 'Asia/Phnom_Penh')::time BETWEEN ? AND ?)::boolean",
                  start_time,
                  end_time
                )
              ),
              public?: true

    calculate :full_subject_calc,
              :string,
              expr("(" <> time_range <> ") - " <> subject_calc <> " - " <> days_of_week.value),
              public?: true

    calculate :days_of_week_sort_order, :integer, expr(days_of_week.sort_order), public?: true
  end
end
