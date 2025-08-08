defmodule AshGraphql.Types.ExamType do
  @i18n_values [
    %{
      km: "ប្រចាំខែ",
      en: "Monthly",
      value: :monthly
    },
    %{
      km: "ប្រចាំឆមាស",
      en: "Semester",
      value: :semester
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :exam_type
  def graphql_input_type(_), do: :exam_type_input

  def graphql_describe_enum_value(:monthly), do: "Monthly"
  def graphql_describe_enum_value(:semester), do: "Semester"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
