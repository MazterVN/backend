defmodule Sms.Util.String do
  @moduledoc """
  String case manipulation utilities.
  """

  alias Sms.Util.String.Impl

  defdelegate to_snake(data), to: Helper.Encoder.Recase
  defdelegate to_camel(data), to: Helper.Encoder.Recase
  defdelegate to_camel_case!(key), to: Impl
  defdelegate to_snake_case!(key), to: Impl
  defdelegate to_upcase(data), to: Impl
  defdelegate to_downcase(data), to: Impl
  defdelegate to_capitalize(data), to: Impl
  defdelegate to_string!(data), to: Impl
end
