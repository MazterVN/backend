defmodule Sms.Util.Ash.ReactorGenericAction do
  @moduledoc """
  Provides common Reactor action behavior for Ash resources in better error handling and execution.
  This module can be used to standardize error handling and reactor execution across actions.
  """

  defmacro __using__(_opts) do
    quote do
      alias Ash.ActionInput
      alias Sms.Util.Ash.GeneralError
      alias Ash.Resource.Actions.Implementation

      @spec run(Ash.ActionInput.t(), Implementation.Context.t(), Reactor.options()) ::
              {:ok, term()} | {:error, term()}
      def run(
            %ActionInput{
              arguments: inputs,
              context: input_context,
              action: %Ash.Resource.Actions.Action{transaction?: transaction?}
            },
            context,
            run_opts \\ []
          ) do
        context =
          Ash.Context.to_opts(context)
          |> Map.new()
          |> Map.put(:context, Map.drop(input_context, [:private]))

        run_opts =
          if transaction?,
            do: Keyword.put(run_opts, :async?, false),
            else: run_opts

        case Reactor.run(__MODULE__, inputs, context, run_opts) do
          {:ok, value} ->
            {:ok, value}

          {:error, error} ->
            {:error, find_error(error)}

          error ->
            {:error, %GeneralError{message: inspect(error)}}
        end
      end

      defp find_error(%{errors: [%{error: error} | _]}), do: find_error(error)
      defp find_error(%{errors: [error | _]}), do: find_error(error)
      defp find_error(error), do: error

      # Extract context
      ash_step :action_context do
        run fn _, context ->
          {:ok, context}
        end
      end
    end
  end
end
