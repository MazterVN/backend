defmodule GradeApp.Helper do
  defmodule LanguageFilter do
    alias Ash.Query
    require Ash.Query

    def apply_filter(%Query{arguments: %{language: language}} = query) do
      Query.filter(query, language == ^language)
    end

    def apply_filter(query), do: query
  end
end
