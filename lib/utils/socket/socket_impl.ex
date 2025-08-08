defmodule Sms.Util.Socket.Impl do
  @moduledoc """
  Implementation module for socket-related utilities.
  """

  alias Ash.PlugHelpers
  alias Ash.Helpers

  @spec set_plug_context(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def set_plug_context(conn, context) do
    prev_context = PlugHelpers.get_context(conn) || %{}
    PlugHelpers.set_context(conn, Helpers.deep_merge_maps(prev_context, context))
  end

  @spec assign_socket_context(Phoenix.Socket.t(), map()) :: Phoenix.Socket.t()
  def assign_socket_context(%Phoenix.Socket{} = socket, map) do
    context = get_socket_context(socket)

    socket
    |> Phoenix.Socket.assign(:context, Helpers.deep_merge_maps(context, map))
  end

  @spec get_socket_language(Phoenix.Socket.t() | Phoenix.LiveView.Socket.t()) :: atom()
  def get_socket_language(socket) do
    get_socket_context(socket)
    |> Map.get(:language, :km)
  end

  @spec get_socket_tz(Phoenix.Socket.t() | Phoenix.LiveView.Socket.t()) :: String.t()
  def get_socket_tz(socket) do
    get_socket_context(socket)
    |> Map.get(:tz, "Asia/Phnom_Penh")
  end

  def spark_opts_to_options(self, take \\ nil)

  def spark_opts_to_options(self, nil) do
    Enum.reduce(self.__set__, [], fn key, acc ->
      [{key, Map.get(self, key)} | acc]
    end)
  end

  def spark_opts_to_options(self, take) do
    self
    |> spark_opts_to_options()
    |> Keyword.take(take)
  end

  defp get_socket_context(%{assigns: %{context: context}}), do: context || %{}
  defp get_socket_context(_), do: %{}
end
