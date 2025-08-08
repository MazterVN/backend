defmodule ServiceFeeCalc do
  use Ash.Resource.Calculation

  def load(_query, _opts, _context) do
    [service: [service_fees: [:month_repeat, :price, :fixed_discount]]]
  end

  def calculate(_records, _, _context) do
    # Enum.map(records, fn record ->
    #   record.service.service_fees
    #   |> Enum.sort(&(&1.month_repeat < &2.month_repeat))
    # end)
    []
  end
end
