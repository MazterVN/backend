defmodule TimetableApp.Resources.Timetable.Dsl.Actions.GetAsTable do
  defmodule Preparations.Index do
    alias Sms.Util
    alias Ash.UUID
    alias GradeApp.Resources.DaysOfWeek
    alias TimetableApp.Resources.Timetable
    alias Ash.Query
    use Ash.Resource.Preparation
    @impl true
    def prepare(query, _opts, context) do
      actor = Util.context_actor(context)
      subject_grouping_id = Query.get_argument(query, :subject_grouping_id)
      service_detail_id = Query.get_argument(query, :service_detail_id)

      query
      |> based_query(subject_grouping_id, service_detail_id)
      |> after_action(subject_grouping_id, service_detail_id, actor)
    end

    @spec based_query(Query.t() | Ash.Resource.t(), String.t(), String.t()) :: Query.t()
    defp based_query(query, subject_grouping_id, service_detail_id) do
      query
      |> Query.filter(
        subject_grouping_id == ^subject_grouping_id and
          service_detail_id == ^service_detail_id
      )
      |> Query.limit(1)
    end

    @spec after_action(Query.t(), String.t(), String.t(), map()) :: Query.t()
    defp after_action(query, subject_grouping_id, service_detail_id, actor) do
      Query.after_action(query, fn _q, records ->
        records =
          case records do
            [] ->
              [build_timetable(subject_grouping_id, service_detail_id)]

            records ->
              records
          end

        fill_missing_header(query, records, subject_grouping_id, service_detail_id, actor)
        {:ok, records}
      end)
    end

    @spec fill_missing_header(Query.t(), [Ash.Resource.record()], String.t(), String.t(), map()) ::
            no_return()
    defp fill_missing_header(query, records, subject_grouping_id, service_detail_id, actor) do
      context = Map.get(query, :context, %{})
      headers = get_headers(List.first(records), context, actor)

      items =
        query
        |> based_query(subject_grouping_id, service_detail_id)
        |> Query.unset(:action)
        |> Query.load(times: :days)
        |> Ash.read_one!(actor: actor)

      times = Map.get(items || %{}, :times, [])
      Enum.each(times, &do_fill_missing_header(&1, headers, actor))
    end

    @spec build_timetable(String.t(), String.t()) :: Ash.Resource.record()
    defp build_timetable(subject_grouping_id, service_detail_id) do
      %Timetable{
        id: Ash.UUID.generate(),
        subject_grouping_id: subject_grouping_id,
        service_detail_id: service_detail_id
      }
    end

    @spec get_headers(Ash.Resource.record(), map(), map()) :: [Ash.Resource.record()]
    defp get_headers(record, context, actor) do
      days_of_week =
        DaysOfWeek
        |> Query.set_context(context)
        |> Query.select([:id, :sort_order])
        |> Query.load([:value])

      record
      |> Ash.load!([headers: days_of_week], actor: actor, context: context)
      |> Map.get(:headers, [])
    end

    @spec do_fill_missing_header(
            Ash.Resource.record(),
            [Ash.Resource.record()],
            map()
          ) :: no_return()
    defp do_fill_missing_header(time, headers, actor) do
      %{
        subject_grouping_id: subject_grouping_id,
        service_detail_id: service_detail_id,
        start_time: start_time,
        end_time: end_time,
        days: days
      } =
        time

      Enum.each(headers, fn header ->
        if is_nil(Enum.find(days, &(&1.days_of_week_id == header.id))) do
          new_item =
            %Timetable{
              id: UUID.generate(),
              start_time: start_time,
              end_time: end_time,
              days_of_week_id: header.id,
              subject_grouping_id: subject_grouping_id,
              service_detail_id: service_detail_id
            }

          create_missing_header(new_item, actor)
        end
      end)
    end

    @spec create_missing_header(Ash.Resource.record(), map()) :: Ash.Resource.record()
    defp create_missing_header(item, actor) do
      input =
        Map.take(item, [
          :id,
          :start_time,
          :end_time,
          :days_of_week_id,
          :days_of_week_order,
          :subject_grouping_id,
          :service_detail_id
        ])

      Timetable.create!(input, actor: actor, skip_unknown_inputs: :*)
      item
    end
  end
end
