defmodule AccountApp.Resources.Menu.Dsl.Calculations.Index do
  defmodule LocalizedGettextId do
    use Ash.Resource.Calculation

    def load(_query, _opts, _context) do
      [:gettext_id]
    end

    def calculate(records, _, _context) do
      Enum.map(records, fn
        %{gettext_id: gettext_id} ->
          Gettext.gettext(SmsWeb.Gettext, gettext_id)

        _ ->
          ""
      end)
    end
  end
end
