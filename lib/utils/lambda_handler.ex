defmodule Sms.LambdaHandler do
  alias Sms.Util

  @spec invoke_lambda(String.t(), String.t(), map(), String.t(), String.t()) ::
          {:ok, map()} | {:error, any()}
  def invoke_lambda(
        lambda_function,
        template_name,
        data,
        extension \\ ".pdf",
        content_type \\ "application/pdf"
      ) do
    payload = create_payload(template_name, data, extension, content_type)

    lambda_function
    |> ExAws.Lambda.invoke(payload, %{})
    |> ExAws.request(region: Application.get_env(:ex_aws, :region))
  end

  @spec create_payload(String.t(), map(), String.t(), String.t()) :: map()
  defp create_payload(template_name, data, extension, content_type) do
    payload = %{
      render_request: %{
        template: %{name: template_name},
        extension: extension,
        content_type: content_type,
        data: data
      }
    }

    Util.codable(payload)
  end
end
