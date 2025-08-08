defmodule AttendanceApp.Resources.StudentAttendance do
  use Ash.Resource,
    domain: AttendanceApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "student_attendances"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"

    references do
      reference :student_service, on_update: :update
    end
  end

  identities do
    identity :unique,
             [
               :student_service_id,
               :timetable_id,
               :datetime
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:student_attendance_versions]})
    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :student_attendances

    queries do
      list :list_student_attendances, :list
      list :read_student_attendance_with_generate, :read_with_generate
    end

    mutations do
      update :update_related_student_attendance, :update_related
      action :batch_update_related_student_attendance, :batch_update_related
    end
  end

  code_interface do
    define :update, action: :update
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      argument :start_date, :date
      argument :end_date, :date
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :read_with_date do
      argument :date, :date, allow_nil?: false
      filter expr(fragment("DATE(?)", datetime) == ^arg(:date))
    end

    read :read_with_generate do
      transaction? true
      argument :start_date, :date, allow_nil?: false
      argument :end_date, :date, allow_nil?: false
      argument :timetable_ids, {:array, :uuid}, allow_nil?: true
      argument :student_service_ids, {:array, :uuid}, allow_nil?: true

      filter expr(
               fragment(
                 "DATE(?) BETWEEN ? AND ?",
                 datetime,
                 ^arg(:start_date),
                 ^arg(:end_date)
               )
             )

      filter expr(timetable_id in ^arg(:timetable_ids))
      filter expr(student_service_id in ^arg(:student_service_ids))
      prepare __MODULE__.Dsl.Actions.ReadWithGenerate.Preparations.GenerateMissing
    end

    update :update_related do
      argument :attachments, {:array, :map}, allow_nil?: false
      change manage_relationship(:attachments, type: :direct_control)
    end

    action :batch_update_related, :boolean do
      transaction? true

      argument :student_attendances, {:array, __MODULE__.Dsl.Types.StudentAttendance},
        allow_nil?: false

      run __MODULE__.Dsl.Actions.BatchUpdate
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true, public?: true
    attribute :is_absent, :boolean, default: false, public?: true
    attribute :type, __MODULE__.Dsl.Attributes.Type, default: :present, public?: true
    attribute :late_time, :integer, default: 0, public?: true
    attribute :note, :string, public?: true
    attribute :datetime, :utc_datetime, allow_nil?: false, public?: true
    attribute :draft_at, :utc_datetime, public?: true
    attribute :checked, :boolean, default: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :attachments, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "student_attendance_attachments"}},
      destination_attribute: :resource_id,
      sort: [id: :asc],
      public?: true

    belongs_to :student_service, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end

    has_one :student, StudentApp.Resources.Student do
      no_attributes? true
      filter expr(id == parent(student_id))
      public? true
    end

    belongs_to :timetable, TimetableApp.Resources.Timetable do
      allow_nil? false
      public? true
    end
  end

  calculations do
    calculate :student_id, :uuid, expr(student_service.student_id), public?: true
  end
end
