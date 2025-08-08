defmodule Utils.Absinthe do
  @moduledoc """
  Utility functions for working with Absinthe/GraphQL.
  """

  alias Sms.Util.Ash.GeneralError
  alias Sms.Util
  alias Absinthe.{Phase, Pipeline}

  @type options :: [
          variables: map(),
          context: map(),
          actor: map()
        ]

  @spec data(
          binary() | Absinthe.Language.Source.t() | Absinthe.Language.Document.t(),
          Absinthe.Schema.t(),
          options()
        ) :: map() | list(map())
  def data(document, schema, options \\ []) do
    variables =
      options
      |> Keyword.get(:variables, %{})
      |> Util.codable(:camel)

    context =
      options
      |> Keyword.get(:context, %{})
      |> Map.drop([:private])
      |> Util.codable(:atom)

    actor = Keyword.get(options, :actor, nil)

    root_context =
      %{context: context, actor: actor}

    document
    |> Absinthe.run(schema, variables: variables, context: root_context)
    |> do_data()
  end

  @doc """
  Extracts argument data from a GraphQL document.
  Inspired by `Absinthe.run/3`

  ## Example
      document = \"\"\"
      query GetUser($id: ID!) {
        user(id: $id) {
          name
        }
      }
      \"\"\"

      Utils.Absinthe.argument_data(document, MyApp.Schema, variables: %{"id" => "123"})
      # => %{"id" => "123"}
  """
  def argument_data(document, schema, options \\ []) do
    options = Keyword.merge(default_options(), options)

    schema
    |> build_pipeline(options)
    |> remove_argument_phases()
    |> run_pipeline(document)
    |> do_argument_data()
  end

  defp default_options do
    [
      adapter: Absinthe.Adapter.LanguageConventions,
      operation_name: nil,
      variables: %{},
      context: %{},
      root_value: %{},
      validation_result_phase: Phase.Document.Validation.Result,
      result_phase: Phase.Document.Result,
      jump_phases: true
    ]
  end

  defp build_pipeline(schema, options) do
    schema
    |> Pipeline.for_document(options)
  end

  defp remove_argument_phases(pipeline) do
    pipeline
    |> Enum.reject(&match?({Phase.Telemetry, _}, &1))
    |> Enum.reject(&match?(Phase.Document.Directives, &1))
    |> Enum.reject(&match?({Phase.Document.Complexity.Analysis, _}, &1))
    |> Enum.reject(&match?({Phase.Document.Complexity.Result, _}, &1))
    |> Enum.reject(&match?({Phase.Subscription.SubscribeSelf, _}, &1))
    |> Enum.reject(&match?({Phase.Document.Execution.Resolution, _}, &1))
    |> Enum.reject(&match?(Phase.Document.Result, &1))
  end

  defp run_pipeline(pipeline, document) do
    case Pipeline.run(document, pipeline) do
      {:ok, result, _} -> result
      {:error, message, _} -> raise %GeneralError{message: message}
    end
  end

  defp do_argument_data(result) do
    result
    |> Map.get(:operations, [%{}])
    |> List.first()
    |> Map.get(:selections, [%{}])
    |> List.first()
    |> Map.get(:argument_data, %{})
  end

  defp do_data({:ok, %{errors: [error | _]}}) do
    raise %GeneralError{
      message: Map.get(error, :message, "Unknown error"),
      field: Map.get(error, :field, "Unknown field")
    }
  end

  defp do_data({:error, message}) do
    raise %GeneralError{
      message: message
    }
  end

  defp do_data({:ok, %{data: data}}) when is_map(data) do
    data
    |> Map.values()
    |> List.first()
    |> Util.codable(:atom)
  end

  defp do_data(_), do: %{}
end
