defmodule SmsWeb.Router.Plug.SetContext do
  @moduledoc """
  A plug that extracts GraphQL context from the request and sets it in the connection.
  This plug is specifically designed to work with Absinthe/GraphQL requests and filters
  out pagination-related fields from the context.

  ## Implementation Details

  The plug performs these operations:
  1. Extracts GraphQL context from request parameters, returning empty map if no valid query is found
  2. Filters out pagination-related fields (datamanager, limit, offset, take, skip)
  3. Sets the filtered context in the connection
  """

  @behaviour Plug
  alias Sms.Util

  @filtered_keys [:datamanager, :limit, :offset, :take, :skip, :sort, :filter, :input]
  @type context :: %{optional(atom()) => any()}

  @impl Plug
  @doc """
  Initializes the plug with the given options.
  """
  @spec init(Plug.opts()) :: Plug.opts()
  def init(opts), do: opts

  @impl Plug
  @doc """
  Processes the connection and sets the GraphQL context.

  This function:
  1. Extracts GraphQL context from the request parameters
  2. Filters out pagination-related fields
  3. Sets the filtered context in the connection
  """
  @spec call(Plug.Conn.t(), Plug.opts()) :: Plug.Conn.t()
  def call(conn, _opts) do
    context =
      conn
      |> get_context()
      |> filter_context()

    Util.set_plug_context(conn, context)
  end

  @spec get_context(Plug.Conn.t()) :: context()
  defp get_context(%Plug.Conn{params: %{"query" => query, "variables" => variables}}) do
    try do
      Utils.Absinthe.argument_data(query, SmsWeb.GraphqlSchema, variables: variables)
    rescue
      _ -> %{}
    end
  end

  defp get_context(_), do: %{}

  @spec filter_context(context()) :: context()
  defp filter_context(context) when is_map(context) do
    Map.drop(context, @filtered_keys)
  end

  defp filter_context(_), do: %{}
end
