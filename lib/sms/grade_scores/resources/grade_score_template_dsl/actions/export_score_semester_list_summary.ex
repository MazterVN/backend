defmodule GradeScoreApp.Resources.GradeScoreTemplate.Dsl.Actions.ExportScoreSemesterListSummary do
  @moduledoc """
  Handles the export of semester score list summary through AWS Lambda integration.
  """

  alias Sms.{GeneratedGraphQL, LambdaHandler, Util}
  alias Sms.Util.Ash.GeneralError
  alias Utils.Absinthe

  use Ash.Resource.Actions.Implementation

  @doc """
  Executes the score semester list export process.
  Returns `{:ok, url}` on success or `{:error, error}` on failure.
  """
  @impl true
  def run(input, _opts, context) do
    actor = Util.context_actor(context)
    document = GeneratedGraphQL.score_semester_list_summary_data()
    arguments = Map.get(input, :arguments, %{})
    format = Map.get(arguments, :format, :pdf)

    extension = Util.extension(format)
    content_type = Util.content_type(format)

    template_name =
      if format == :pdf,
        do: "score-semester-list-summary",
        else: "score-semester-list-summary-(#{format})"

    data =
      document
      |> Absinthe.data(SmsWeb.GraphqlSchema,
        variables: arguments,
        context: Map.get(input, :context, %{}),
        actor: actor
      )

    LambdaHandler.invoke_lambda(
      "jsreport-sls-production-pks-001",
      template_name,
      data,
      extension,
      content_type
    )
    |> handle_lambda_response()
  end

  # Private functions
  defp handle_lambda_response({:ok, %{"body" => url, "statusCode" => 200}}), do: {:ok, url}

  defp handle_lambda_response({:ok, %{"errorMessage" => error}}) do
    {:error,
     %GeneralError{
       message: "Failed to export: #{error}",
       field: "score-semester-list-summary",
       value: "jsreport-sls-production-pks-001"
     }}
  end

  defp handle_lambda_response(error) do
    {:error,
     %GeneralError{
       message: "Failed to export: #{inspect(error)}",
       field: "score-semester-list-summary",
       value: "jsreport-sls-production-pks-001"
     }}
  end
end
