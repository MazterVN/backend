defmodule GradeScoreApp.Resources.GradeScoreTemplate.Dsl.Actions.Preparations.PrepareTemplate do
  @moduledoc """
  Preparation module for grade score templates. Handles the creation of student service score template details
  based on existing student services and their associated templates.
  """

  use Ash.Resource.Preparation

  alias Ash.{Query, UUID}
  alias ServiceApp.Resources.StudentServiceScoreTemplateDetail
  alias Sms.{GeneratedGraphQL, Util}
  alias Utils.Absinthe

  @doc """
  Prepares the grade score template by creating necessary student service score template details.

  Returns the original query if successful, or adds an error if the bulk creation fails.
  """
  @spec prepare(Ash.Query.t(), keyword(), map()) :: Ash.Query.t()
  def prepare(query, _opts, context) do
    actor = Util.context_actor(context)

    student_services =
      GeneratedGraphQL.score_template_preparation_data()
      |> Absinthe.data(SmsWeb.GraphqlSchema,
        variables: Map.get(query, :arguments, %{}),
        context: Map.get(query, :context, %{}),
        actor: actor
      )
      |> Map.get(:student_services)

    case create_template_details(student_services, actor) do
      %Ash.BulkResult{status: :error} ->
        Query.add_error(query, "Failed to create grade score template details")

      _ ->
        query
    end
  end

  # Private Functions

  @spec create_template_details(list(map()), map()) :: Ash.BulkResult.t()
  defp create_template_details(student_services, actor) do
    student_services
    |> missing_grade_score_template_details()
    |> Ash.bulk_create(StudentServiceScoreTemplateDetail, :create, actor: actor)
  end

  @spec missing_grade_score_template_details(list(map())) :: list(map())
  defp missing_grade_score_template_details(student_services) do
    student_services
    |> Enum.flat_map(fn
      %{
        id: student_service_id,
        score_month_templates: grade_score_template_details,
        student_service_score_template_details: student_service_score_template_details
      } ->
        grade_score_template_details
        |> reject_created_grade_score_template_details(student_service_score_template_details)
        |> Enum.map(&build_student_service_score_template_detail(&1, student_service_id))

      _ ->
        []
    end)
  end

  @spec reject_created_grade_score_template_details(list(map()), list(map())) :: list(map())
  defp reject_created_grade_score_template_details(
         grade_score_template_details,
         student_service_score_template_details
       ) do
    ids = Enum.map(student_service_score_template_details, & &1.grade_score_template_detail_id)
    Enum.filter(grade_score_template_details, &(&1.id not in ids))
  end

  @spec build_student_service_score_template_detail(map(), binary()) :: map()
  defp build_student_service_score_template_detail(gstd, student_service_id) do
    %StudentServiceScoreTemplateDetail{
      id: UUID.generate(),
      grade_score_template_detail_id: gstd.id,
      student_service_id: student_service_id
    }
    |> Map.take([:id, :grade_score_template_detail_id, :student_service_id])
  end
end
