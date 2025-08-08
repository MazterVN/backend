defmodule ServiceApp.Resources.StudentService.Dsl.Actions.ListWithAttendance do
  require Ash.Query
  alias Ash.Query

  defmodule Preparations.EnsureDailyAttendanceExists do
    alias TimetableApp.Resources.Timetable
    alias AttendanceApp.Resources.StudentAttendance
    alias Sms.Util
    use Ash.Resource.Preparation

    def prepare(query, _opts, context) do
      actor = Util.context_actor(context)
      query |> Query.after_action(&process_attendance_records(&1, &2, actor))
    end

    @spec process_attendance_records(Ash.Query.t(), [Ash.Resource.record()], map()) ::
            {:ok, [Ash.Resource.record()]} | {:error, map()}
    defp process_attendance_records(query, records, actor) do
      with {:ok, valid} <- validate_attendance_date(query, actor),
           true <- valid do
        create_missing_attendance_records(query, records, actor)
      else
        false ->
          {:error,
           %Ash.Error.Query.InvalidArgument{
             message: "Filter date is not on the same weekday as the timetable.",
             field: :filter_date,
             value: Query.get_argument(query, :filter_date)
           }}
      end
    end

    @spec validate_attendance_date(Ash.Query.t(), map()) :: {:ok, boolean()}
    defp validate_attendance_date(query, actor) do
      filter_date = Query.get_argument(query, :filter_date)
      timetable_id = Query.get_argument(query, :timetable_id)

      result =
        current_weekday(filter_date) == timetable_weekday(timetable_id, actor)

      {:ok, result}
    end

    @spec current_weekday(DateTime.t() | Date.t()) :: integer()
    defp current_weekday(filter_date) do
      filter_date
      |> Timex.weekday()
    end

    @spec timetable_weekday(String.t(), map()) :: integer()
    defp timetable_weekday(timetable_id, actor) do
      Timetable.weekday!(timetable_id, actor: actor)
    end

    @spec attendance_datetime(Date.t()) :: DateTime.t()
    defp attendance_datetime(filter_date) do
      %{hour: hour, minute: minute, second: second} = Timex.now()

      filter_date
      |> Timex.to_datetime()
      |> Timex.set(hour: hour, minute: minute, second: second)
    end

    @spec generate_missing_attendance([Ash.Resource.record()], String.t(), DateTime.t()) ::
            [Ash.Resource.record()]
    defp generate_missing_attendance(records, timetable_id, datetime) do
      records
      |> Enum.filter(&is_nil(&1.attendance))
      |> Enum.map(&create_attendance(&1.id, timetable_id, datetime))
    end

    @spec load_records_with_context([Ash.Resource.record()], map(), map()) ::
            [Ash.Resource.record()]
    defp load_records_with_context(records, actor, context) do
      attendance =
        StudentAttendance
        |> Query.set_context(context)

      records
      |> Ash.load!([attendance: attendance], actor: actor)
    end

    @spec create_attendance(String.t(), String.t(), DateTime.t()) :: Ash.Resource.record()
    defp create_attendance(student_service_id, timetable_id, datetime) do
      %StudentAttendance{
        id: Ash.UUID.generate(),
        timetable_id: timetable_id,
        student_service_id: student_service_id,
        datetime: datetime,
        attachments: [],
        is_absent: false,
        late_time: 0,
        type: :present,
        note: nil,
        draft_at: Timex.now()
      }
      |> Map.take([
        :id,
        :timetable_id,
        :student_service_id,
        :datetime,
        :is_absent,
        :late_time,
        :type,
        :note,
        :draft_at
      ])
    end

    @spec create_missing_attendance_records(Ash.Query.t(), [Ash.Resource.record()], map()) ::
            {:ok, [Ash.Resource.record()]}
    defp create_missing_attendance_records(query, records, actor) do
      context = Map.get(query, :context)
      timetable_id = Query.get_argument(query, :timetable_id)
      filter_date = Query.get_argument(query, :filter_date)
      datetime = attendance_datetime(filter_date)

      records
      |> load_records_with_context(actor, context)
      |> generate_missing_attendance(timetable_id, datetime)
      |> create_attendance_records(actor)

      {:ok, records}
    end

    @spec create_attendance_records([Ash.Resource.record()], map()) :: term()
    defp create_attendance_records(attendance_records, actor) do
      Ash.bulk_create!(attendance_records, StudentAttendance, :create,
        actor: actor,
        return_errors?: true
      )
    end
  end
end
