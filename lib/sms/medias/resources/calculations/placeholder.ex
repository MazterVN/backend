defmodule MediaApp.Resources.Calculations.Placeholder do
  use Ash.Resource.Calculation
  @impl true
  def load(_query, _opts, _context) do
    []
  end

  @impl true
  def calculate(records, _opts, _context) do
    placeholder = Application.get_env(:sms, :placeholder_image) || ""

    Enum.map(records, fn _ -> placeholder end)
  end
end
