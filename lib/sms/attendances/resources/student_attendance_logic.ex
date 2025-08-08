defmodule AttendanceApp.Resources.StudentAttendance.Logic do
  alias AttendanceApp.Resources.StudentAttendance
  alias Ash.Query
  require Ash.Query
  import Sms.Util, only: [to_iso8601_list: 1]

  def modify_datetime(inputs) do
    inputs
    |> Enum.map(&Map.put(&1, "datetime", add_current_time_to_datetime_string(&1["datetime"])))
  end

  def for_multiple_dates(student_service_id, timetable_ids, dates, timetable_with_dates, actor) do
    generated =
      timetable_with_dates
      |> Enum.map(fn t ->
        %StudentAttendance{
          id: Ash.UUID.generate(),
          student_service_id: student_service_id,
          timetable_id: t["timetable_id"],
          is_absent: true,
          type: :absent_excused,
          late_time: 0,
          note: nil,
          datetime: add_time_to_date_string(t["date"]),
          attachments: []
        }
      end)

    date_strings = to_iso8601_list(dates)

    existed =
      StudentAttendance
      |> Query.filter(
        type(datetime, :date) in ^date_strings and
          student_service_id == ^student_service_id and timetable_id in ^timetable_ids
      )
      |> Ash.read!(actor: actor)

    existed_timetable_ids =
      existed
      |> Enum.map(& &1.timetable_id)

    existed_dates =
      existed
      |> Enum.map(&Timex.to_date(&1.datetime))

    generated =
      generated
      |> Enum.reject(fn el ->
        Timex.to_date(el.datetime) in existed_dates and
          el.timetable_id in existed_timetable_ids
      end)

    (generated ++ existed)
    |> Ash.load!(
      [
        timetable: [:subject_calc, :time_range],
        student_service: [student: :profile]
      ],
      actor: actor
    )
  end

  defp add_current_time_to_datetime_string(date) do
    utc_time = Time.utc_now()

    {:ok, date, _} =
      date
      |> DateTime.from_iso8601()

    date =
      date
      |> Timex.to_date()
      |> Timex.to_datetime()

    Timex.set(date, hour: utc_time.hour, minute: utc_time.minute, second: utc_time.second)
  end

  defp add_time_to_date_string(date) do
    utc_time = Time.utc_now()

    date =
      date
      |> Timex.parse!("{YYYY}-{0M}-{0D}")
      |> Timex.to_datetime()

    Timex.set(date, hour: utc_time.hour, minute: utc_time.minute, second: utc_time.second)
  end
end
