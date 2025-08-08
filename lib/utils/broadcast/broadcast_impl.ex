defmodule Sms.Util.Broadcast.Impl do
  @moduledoc """
  Implementation module for broadcasting and communication utilities.
  """

  def topic_broadcast!(socket, topic, event, payload) do
    socket = Map.put(socket, :topic, topic)
    Phoenix.Channel.broadcast!(socket, event, payload)
  end

  def topic_push!(socket, topic, event, payload) do
    socket = Map.put(socket, :topic, topic)
    Phoenix.Channel.push(socket, event, payload)
  end

  def endpoint_broadcast!(topic, event, payload) do
    SmsWeb.Endpoint.broadcast!(topic, event, payload)
  end
end
