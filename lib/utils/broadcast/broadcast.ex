defmodule Sms.Util.Broadcast do
  @moduledoc """
  Utility functions for Phoenix PubSub broadcasting.
  """

  alias Sms.Util.Broadcast.Impl

  defdelegate topic_broadcast!(socket, topic, event, payload), to: Impl
  defdelegate endpoint_broadcast!(topic, event, payload), to: Impl
  defdelegate topic_push!(socket, topic, event, payload), to: Impl
end
