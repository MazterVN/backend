defmodule GradeScoreApp.Resources.SubjectGrouping.Dsl.Actions.ExportScoreMonthlyRankingTable do
  @moduledoc """
  Handles the export of monthly score ranking table through AWS Lambda integration.
  """

  alias Sms.{GeneratedGraphQL, LambdaHandler, Util}
  alias Sms.Util.Ash.GeneralError
  alias Utils.Absinthe

  use Ash.Resource.Actions.Implementation

  @doc """
  Executes the score monthly ranking table export process.
  Returns `{:ok, url}` on success or `{:error, error}` on failure.
  """
  @impl true
  def run(input, _opts, context) do
    actor = Util.context_actor(context)
    document = GeneratedGraphQL.score_monthly_ranking_table_data()
    arguments = Map.get(input, :arguments, %{})
    format = Map.get(arguments, :format, :pdf)

    extension = Util.extension(format)
    content_type = Util.content_type(format)

    template_name =
      if format == :pdf,
        do: "score-monthly-ranking-table",
        else: "score-monthly-ranking-table-(#{format})"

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
       field: "score-monthly-ranking-table",
       value: "jsreport-sls-production-pks-001"
     }}
  end

  defp handle_lambda_response(error) do
    {:error,
     %GeneralError{
       message: "Failed to export: #{inspect(error)}",
       field: "score-monthly-ranking-table",
       value: "jsreport-sls-production-pks-001"
     }}
  end
end
