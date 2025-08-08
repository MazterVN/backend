defmodule Sms.Util.Context.Impl do
  @moduledoc """
  Implementation module for context and metadata handling utilities.
  """

  alias Ash.PlugHelpers

  def context_actor(%{actor: actor}), do: actor
  def context_actor(_), do: nil

  @spec put_metadata(Ash.Resource.record(), atom, term) :: Ash.Resource.record()
  def put_metadata(%{__metadata__: _} = record, key, term) do
    Ash.Resource.put_metadata(record, key, term)
  end

  @spec put_metadata(map(), atom, term) :: map()
  def put_metadata(record, key, term) do
    record
    |> Map.put(:__metadata__, [])
    |> Ash.Resource.put_metadata(key, term)
  end

  def get_actor(%Phoenix.Socket{assigns: assigns}) do
    PlugHelpers.get_actor(assigns)
  end

  def get_actor(_), do: nil
end
