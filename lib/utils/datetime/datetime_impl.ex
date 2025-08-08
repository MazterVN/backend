defmodule Sms.Util.DateTime.Impl do
  @moduledoc """
  Implementation module for date and time handling utilities.
  """

  def to_iso8601_list(dates_times) do
    Enum.map(dates_times, &to_iso8601/1)
  end

  defp to_iso8601(date) when is_struct(date, Date) do
    Date.to_iso8601(date)
  end

  defp to_iso8601(datetime) when is_struct(datetime, DateTime) do
    DateTime.to_iso8601(datetime)
  end

  def localize_datetime_format(date, pattern, locale, tz)
      when is_struct(date) and is_bitstring(pattern) do
    date
    |> Timex.to_datetime(tz)
    |> Timex.lformat!(pattern, locale)
  end

  def localize_datetime_format(date, _pattern, _locale), do: date

  @spec collect_dates(Date.t(), Date.t(), list(), boolean()) :: list()
  def collect_dates(_current, _stop, acc, is_running) when not is_running,
    do: Enum.reverse(acc)

  @spec collect_dates(Date.t(), Date.t(), list(), boolean()) :: list()
  def collect_dates(current, stop, acc, is_running) when is_running == true do
    next_date = Timex.shift(current, days: 1)
    # [-1, 0] in range and equal
    collect_dates(next_date, stop, [current | acc], Timex.compare(next_date, stop) in [-1, 0])
  end
end
