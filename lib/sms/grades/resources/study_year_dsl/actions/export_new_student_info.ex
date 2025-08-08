defmodule GradeApp.Resources.StudyYear.Dsl.Actions.ExportNewStudentInfo do
  @moduledoc """
  Handles the export of new student info through AWS Lambda integration.
  """

  alias Sms.{GeneratedGraphQL, LambdaHandler, Util}
  alias Sms.Util.Ash.GeneralError
  alias Utils.Absinthe

  use Ash.Resource.Actions.Implementation

  @doc """
  Executes the new student info export process.
  Returns `{:ok, url}` on success or `{:error, error}` on failure.
  """
  @impl true
  def run(input, _opts, context) do
    actor = Util.context_actor(context)
    document = GeneratedGraphQL.export_new_student_info_data()

    data =
      document
      |> Absinthe.data(SmsWeb.GraphqlSchema,
        variables: Map.get(input, :arguments, %{}),
        context: Map.get(input, :context, %{}),
        actor: actor
      )

    LambdaHandler.invoke_lambda(
      "jsreport-sls-production-pks-001",
      "new-student-info",
      data,
      ".docx",
      "officedocument.wordprocessingml.document"
    )
    |> handle_lambda_response()
  end

  # Private functions
  defp handle_lambda_response({:ok, %{"body" => url, "statusCode" => 200}}), do: {:ok, url}

  defp handle_lambda_response({:ok, %{"errorMessage" => error}}) do
    {:error,
     %GeneralError{
       message: "Failed to export: #{error}",
       field: "new-student-info",
       value: "jsreport-sls-production-pks-001"
     }}
  end

  defp handle_lambda_response(error) do
    {:error,
     %GeneralError{
       message: "Failed to export: #{inspect(error)}",
       field: "new-student-info",
       value: "jsreport-sls-production-pks-001"
     }}
  end
end
