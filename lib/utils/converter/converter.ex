defmodule Sms.Util.Converter do
  @moduledoc """
  Data type conversion utilities.
  """

  alias Sms.Util.Converter.Impl

  defdelegate to_float!(data), to: Impl
  defdelegate to_integer!(data), to: Impl
  defdelegate to_atom!(data), to: Impl
  defdelegate to_string!(data), to: Impl
end
