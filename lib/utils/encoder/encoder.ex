defmodule Sms.Util.Encoder do
  @moduledoc """
  Encoding and attachment handling utilities.
  """

  alias Sms.Util.Encoder.Impl

  defdelegate codable(data, case_type \\ :camel), to: Impl
  defdelegate inspect_codable(data), to: Impl
  defdelegate to_attachment(bucket, key, namespace), to: Impl
end
