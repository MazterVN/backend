defmodule AttendanceApp.Resources.StudentAttendance.Dsl.Actions.ReadWithGenerate do
  defmodule Preparations.GenerateMissing do
    # Aliases
    alias AttendanceApp.Resources.Embedded.StudentAttendance
    alias Ash.Query
    alias AttendanceApp.Resources.StudentAttendance
    alias TimetableApp.Resources.Timetable
    alias Sms.Util

    use Ash.Resource.Preparation

    # Core preparation and action handling
    # --------------------------------
    @spec prepare(Ash.Query.t(), keyword(), map()) :: Ash.Query.t()
    def prepare(query, _opts, context) do
      query
      |> after_action(context)
    end

    @spec after_action(Ash.Query.t(), map()) :: Ash.Query.t()
    defp after_action(query, context) do
      params = extract_params(query, context)

      Query.after_action(query, fn _q, existing_records ->
        complete_records =
          generate_missing(
            params.student_service_ids,
            params.timetable_ids,
            params.start_date,
            params.end_date,
            existing_records,
            params.actor
          )

        {:ok, complete_records}
      end)
    end

    # Parameter handling
    # --------------------------------
    @spec extract_params(Ash.Query.t(), map()) :: %{
            actor: term(),
            start_date: Date.t(),
            end_date: Date.t(),
            timetable_ids: list(binary()),
            student_service_ids: list(binary())
          }
    defp extract_params(query, context) do
      %{
        actor: Util.context_actor(context),
        start_date: Map.get(query.arguments, :start_date),
        end_date: Map.get(query.arguments, :end_date),
        timetable_ids: Map.get(query.arguments, :timetable_ids, []),
        student_service_ids: Map.get(query.arguments, :student_service_ids, [])
      }
    end

    # Record generation
    # --------------------------------
    @spec generate_missing(
            list(binary()),
            list(binary()),
            Date.t(),
            Date.t(),
            list(StudentAttendance.t()),
            term()
          ) :: list(StudentAttendance.t())
    defp generate_missing(
           student_service_ids,
           timetable_ids,
           start_date,
           end_date,
           existing_records,
           actor
         ) do
      schedule_groups = group_timetable_dates(timetable_ids, start_date, end_date, actor)

      student_service_ids
      |> Enum.flat_map(fn student_service_id ->
        schedule_groups
        |> Enum.flat_map(
          &create_or_keep_record(&1.dates, &1.id, student_service_id, existing_records, actor)
        )
      end)
    end

    @spec create_or_keep_record(
            list(Date.t()),
            binary(),
            binary(),
            list(StudentAttendance.t()),
            term()
          ) :: list(StudentAttendance.t())
    defp create_or_keep_record(dates, timetable_id, student_service_id, existing_records, actor) do
      Enum.map(dates, fn date ->
        find_or_create_record(date, timetable_id, student_service_id, existing_records, actor)
      end)
    end

    defp find_or_create_record(date, timetable_id, student_service_id, existing_records, actor) do
      existing_record =
        Enum.find(existing_records, fn record ->
          record.student_service_id == student_service_id and
            record.timetable_id == timetable_id and
            Timex.to_date(record.datetime) == Timex.to_date(date)
        end)

      case existing_record do
        nil -> create_new_record(date, timetable_id, student_service_id, actor)
        record -> record
      end
    end

    defp create_new_record(date, timetable_id, student_service_id, actor) do
      new_record = %StudentAttendance{
        id: Ash.UUID.generate(),
        timetable_id: timetable_id,
        student_service_id: student_service_id,
        datetime: get_timestamp(date),
        attachments: [],
        is_absent: false,
        late_time: 0,
        type: :present,
        note: nil,
        draft_at: Timex.now()
      }

      input =
        Map.take(new_record, [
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

      Ash.create!(StudentAttendance, input, actor: actor)

      new_record
    end

    # Date and time utilities
    # --------------------------------
    @spec get_timestamp(Date.t()) :: DateTime.t()
    defp get_timestamp(date) do
      current_time = Timex.now()

      date
      |> Timex.to_datetime()
      |> Timex.set(
        hour: current_time.hour,
        minute: current_time.minute,
        second: current_time.second
      )
    end

    @spec generate_date_sequence(Date.t(), Date.t()) :: list(Date.t())
    defp generate_date_sequence(start_date, end_date) do
      Util.collect_dates(start_date, end_date, [], Timex.compare(start_date, end_date) == -1)
    end

    # Timetable operations
    # --------------------------------
    @spec group_timetable_dates(list(binary()), Date.t(), Date.t(), term()) :: list(map())
    defp group_timetable_dates(timetable_ids, start_date, end_date, actor) do
      range_dates = generate_date_sequence(start_date, end_date)
      timetables = read_timetables(timetable_ids, actor)

      timetable_ids
      |> Enum.map(fn timetable_id ->
        %{
          id: timetable_id,
          dates: filter_dates_by_timetable(range_dates, timetable_id, timetables)
        }
      end)
    end

    @spec filter_dates_by_timetable(list(Date.t()), binary(), list(map())) :: list(Date.t())
    defp filter_dates_by_timetable(dates, timetable_id, timetables) do
      timetable_day = timetable_weekday(timetable_id, timetables)
      Enum.filter(dates, fn date -> Timex.weekday(date) == timetable_day end)
    end

    @spec read_timetables(list(binary()), term()) :: list(map())
    defp read_timetables(ids, actor) do
      Timetable
      |> Query.filter(id in ^ids)
      |> Query.select([:id])
      |> Query.load([:days_of_week_sort_order])
      |> Ash.read!(actor: actor)
      |> Enum.map(&Map.take(&1, [:id, :days_of_week_sort_order]))
    end

    @spec timetable_weekday(binary(), list(map())) :: integer()
    defp timetable_weekday(id, timetables) do
      (Enum.find(timetables, &(&1.id == id)) || %{})
      |> Map.get(:days_of_week_sort_order, 0)
    end
  end
end
