defmodule ServiceApp.Resources.Service.Dsl.Calculations do
  defmodule StudyYearLocalized do
    alias Sms.Util
    use Ash.Resource.Calculation

    def load(_query, _opts, _context) do
      []
    end

    def calculate(records, _opts, context) do
      actor = Util.context_actor(context)
      records = Ash.load!(records, [study_year: [:name]], actor: actor)

      Enum.map(records, fn
        %{study_year: %{name: name}} ->
          name

        _ ->
          "Not loaded"
      end)
    end
  end
end
