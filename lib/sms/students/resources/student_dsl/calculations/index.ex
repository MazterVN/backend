defmodule StudentApp.Resources.Student.Dsl.Calculations.Index do
  defmodule NameCalc do
    use Ash.Resource.Calculation

    def load(_query, _opts, _context) do
      [:name, :tel, :localized_gender_private]
    end

    def calculate(records, _, _context) do
      Enum.map(records, fn
        %{name: name, localized_gender_private: localized_gender, tel: tel} ->
          "#{name}(#{localized_gender}) - #{tel}"

        _ ->
          ""
      end)
    end
  end
end
