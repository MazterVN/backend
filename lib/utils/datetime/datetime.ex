defmodule Sms.Util.DateTime do
  @moduledoc """
  Date and time handling utilities.
  """

  alias Sms.Util.DateTime.Impl

  defdelegate to_iso8601_list(dates_times), to: Impl
  defdelegate localize_datetime_format(date, pattern, locale), to: Impl
  defdelegate localize_datetime_format(date, pattern, locale, tz), to: Impl
  defdelegate collect_dates(current, stop, acc, is_running), to: Impl
end
