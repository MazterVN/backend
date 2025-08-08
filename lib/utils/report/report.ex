defmodule Sms.Util.Report do
  @moduledoc """
  Report utilities.
  """

  alias Sms.Util.Report.Impl

  defdelegate extension(format), to: Impl
  defdelegate content_type(format), to: Impl
end
