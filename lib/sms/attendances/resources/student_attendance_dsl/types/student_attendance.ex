defmodule AttendanceApp.Resources.StudentAttendance.Dsl.Types.StudentAttendance do
  alias Sms.Resources.Types.Attachment

  use Ash.Type.NewType,
    subtype_of: :map,
    constraints: [
      fields: [
        id: [
          type: :uuid,
          allow_nil?: false
        ],
        student_service_id: [
          type: :uuid,
          allow_nil?: false
        ],
        timetable_id: [
          type: :uuid,
          allow_nil?: false
        ],
        is_absent: [
          type: :boolean,
          allow_nil?: false
        ],
        type: [
          type: AttendanceApp.Resources.StudentAttendance.Dsl.Attributes.Type,
          allow_nil?: false
        ],
        late_time: [
          type: :integer,
          allow_nil?: false
        ],
        note: [
          type: :string
        ],
        attachments: [
          type: {:array, Attachment}
        ],
        datetime: [
          type: :utc_datetime
        ],
        draft_at: [
          type: :utc_datetime
        ],
        checked: [
          type: :boolean
        ]
      ]
    ]

  def graphql_type(_), do: :student_attendance
  def graphql_input_type(_), do: :student_attendance_input
end
