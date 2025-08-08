defmodule Sms.Util.Context do
  @moduledoc """
  Context and metadata handling utilities.
  """

  alias Sms.Util.Context.Impl

  defdelegate context_actor(context), to: Impl
  defdelegate put_metadata(data, key, term), to: Impl
  defdelegate get_actor(socket), to: Impl
end
