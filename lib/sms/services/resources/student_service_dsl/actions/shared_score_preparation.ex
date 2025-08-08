defmodule ServiceApp.Resources.StudentService.Dsl.Actions.Preparations.PrepareScore do
  alias Ash.{Query, UUID}
  alias GradeScoreApp.Resources.GradeScore
  alias Sms.{GeneratedGraphQL, Util}
  use Ash.Resource.Preparation

  def prepare(query, _opts, context) do
    with_preparation? = Query.get_argument(query, :with_preparation)

    if with_preparation? do
      create_missing_scores(query, context)
    end

    query
  end

  defp create_missing_scores(query, context) do
    actor = Util.context_actor(context)
    document = GeneratedGraphQL.list_student_service_with_score()

    subject_grouping_detail_ids =
      query.arguments
      |> Map.get(:subject_grouping_detail_ids, [])
      |> case do
        [] ->
          subject_grouping_id = Query.get_argument(query, :subject_grouping_id)

          GeneratedGraphQL.list_subject_grouping_detail_id_by_subject_grouping_id()
          |> Utils.Absinthe.data(
            SmsWeb.GraphqlSchema,
            variables: %{subject_grouping_id: subject_grouping_id},
            context: %{},
            actor: actor
          )
          |> Map.get(:results)
          |> Enum.map(& &1.id)

        ids ->
          ids
      end

    months_of_year_id = Query.get_argument(query, :months_of_year_id)

    variables =
      query
      |> Map.get(:arguments, %{})
      |> Map.put(:subject_grouping_detail_ids, subject_grouping_detail_ids)

    %{results: results} =
      Utils.Absinthe.data(document, SmsWeb.GraphqlSchema,
        variables: variables,
        context: Map.get(query, :context, %{}),
        actor: actor
      )

    results
    |> Enum.flat_map(
      &create_missing_grade_scores(&1, subject_grouping_detail_ids, months_of_year_id)
    )
    |> Enum.reject(&is_nil/1)
    |> then(&Ash.bulk_create(&1, GradeScore, :create, actor: actor, return_errors?: true))
  end

  defp create_missing_grade_scores(result, subject_grouping_detail_ids, months_of_year_id) do
    Enum.map(subject_grouping_detail_ids, fn sg_detail_id ->
      case Enum.find(result.scores, &match_score?(&1, sg_detail_id, months_of_year_id)) do
        nil ->
          %GradeScore{
            id: UUID.generate(),
            score: 0,
            student_service_id: result.id,
            subject_grouping_detail_id: sg_detail_id,
            months_of_year_id: months_of_year_id
          }
          |> Map.take([
            :id,
            :score,
            :student_service_id,
            :subject_grouping_detail_id,
            :months_of_year_id
          ])

        _ ->
          nil
      end
    end)
  end

  defp match_score?(score, subject_grouping_detail_id, months_of_year_id) do
    score.subject_grouping_detail_id == subject_grouping_detail_id &&
      score.months_of_year_id == months_of_year_id
  end
end
