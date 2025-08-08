defmodule Sms.Util.Socket do
  @moduledoc """
  Socket-related utilities.
  """

  alias Sms.Util.Socket.Impl

  defdelegate set_plug_context(conn, context), to: Impl
  defdelegate assign_socket_context(socket, map), to: Impl
  defdelegate get_socket_language(socket), to: Impl
  defdelegate get_socket_tz(socket), to: Impl
  defdelegate spark_opts_to_options(self, take), to: Impl
end
