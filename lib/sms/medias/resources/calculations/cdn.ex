defmodule MediaApp.Resources.Calculations.CDN do
  use Ash.Resource.Calculation
  @impl true
  def load(_query, _opts, _context) do
    [:bucket, :key]
  end

  @impl true
  def calculate(records, _opts, _context) do
    cdn = Application.get_env(:sms, :cdn_domain) || ""

    Enum.map(records, fn %{bucket: bucket, key: key} ->
      cdn
      |> Path.join(bucket)
      |> Path.join(key)
    end)
  end
end
