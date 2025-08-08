defmodule Sms.Util.Core do
  @moduledoc """
  Core utility functions for the SMS application.
  """

  alias Sms.Util.Impl

  defdelegate bulk_create_upsert(resource, inputs, actor, opts \\ []), to: Sms
  defdelegate build_validation_map(data), to: Impl
end
