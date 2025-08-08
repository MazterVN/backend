defmodule GradeScoreApp.Resources.GradeScoreTemplate.Dsl.Actions.Preparations.SharedSemesterScorePreparation do
  @moduledoc """
  Preparation module for handling semester grade score calculations.
  This module is responsible for preparing and creating semester grade scores
  based on student service data.
  """

  alias Ash.{Query, UUID}
  alias Sms.{GeneratedGraphQL, Util}
  use Ash.Resource.Preparation

  @type score_input :: %{
          id: String.t(),
          score: float(),
          subject_grouping_detail_id: String.t(),
          student_service_id: String.t()
        }

  @doc """
  Prepares the semester grade score data if preparation is requested.
  """
  @spec prepare(Ash.Query.t(), keyword(), map()) :: Ash.Query.t()
  def prepare(query, _opts, context) do
    with_preparation? = Query.get_argument(query, :with_preparation)

    if with_preparation? do
      prepare_semester_grade_score(query, context)
    else
      query
    end
  end

  # Processes and creates semester grade scores from student service data
  @spec prepare_semester_grade_score(Ash.Query.t(), map()) :: Ash.Query.t()
  defp prepare_semester_grade_score(query, context) do
    with actor <- Util.context_actor(context),
         document <- GeneratedGraphQL.shared_semester_score_preparation(),
         student_services <- fetch_student_services(document, query, actor),
         inputs <- process_student_services(student_services) do
      create_semester_grade_scores(inputs, query, actor)
    end
  end

  # Fetches student services data using GraphQL
  @spec fetch_student_services(any(), map(), any()) :: list()
  defp fetch_student_services(document, query, actor) do
    Utils.Absinthe.data(
      document,
      SmsWeb.GraphqlSchema,
      variables: Map.get(query, :arguments, %{}),
      actor: actor,
      context: Map.get(query, :context, %{})
    )
    |> Map.get(:student_services)
  end

  # Processes student services data to generate score inputs
  @spec process_student_services(list()) :: list(score_input())
  defp process_student_services(student_services) do
    Enum.flat_map(student_services, fn student_service ->
      semester_items =
        Map.get(student_service, :semester_student_service_score_template_details, [])

      semester_items
      |> calculate_scores()
      |> Map.values()
      |> Enum.map(&update_score(&1, semester_items))
    end)
  end

  # Calculates scores from semester items
  @spec calculate_scores(list()) :: map()
  defp calculate_scores(semester_items) do
    Enum.reduce(
      semester_items,
      %{},
      fn %{scores: scores}, acc ->
        process_scores(scores, acc)
      end
    )
  end

  # Processes individual scores and accumulates them
  @spec process_scores(list(), map()) :: map()
  defp process_scores(scores, acc) do
    Enum.reduce(scores, acc, fn score, acc ->
      Map.update(
        acc,
        score.subject_grouping_detail_id,
        %{
          id: UUID.generate(),
          score: score.score,
          subject_grouping_detail_id: score.subject_grouping_detail_id,
          student_service_id: score.student_service_id
        },
        &Map.merge(&1, %{score: &1.score + score.score})
      )
    end)
  end

  # Creates semester grade scores in bulk
  @spec create_semester_grade_scores(list(score_input()), Ash.Query.t(), any()) :: Ash.Query.t()
  defp create_semester_grade_scores(inputs, query, actor) do
    case Ash.bulk_create(inputs, GradeScoreApp.Resources.SemesterGradeScore, :create,
           actor: actor,
           return_errors?: true,
           upsert?: true,
           upsert_identity: :unique,
           # fields to update when upserting
           upsert_fields: [:score]
         ) do
      %Ash.BulkResult{status: :error} ->
        Query.add_error(query, "Failed to create semester grade scores")

      _ ->
        query
    end
  end

  # Updates the score by calculating the average based on semester items
  @spec update_score(score_input(), list()) :: score_input()
  defp update_score(score, semester_items) do
    score
    |> Map.update(:score, score.score, &(&1 / length(semester_items)))
  end
end
