defmodule AshGraphql.Types.ShiftType do
  @i18n_values [
    %{
      km: "ថ្នាក់ពេញម៉ោង",
      en: "Full Time",
      value: :fulltime
    },
    %{
      km: "ផ្សេងៗ",
      en: "Other",
      value: :other
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :shift_type
  def graphql_input_type(_), do: :shift_type

  def graphql_describe_enum_value(:fulltime), do: "Full Time"
  def graphql_describe_enum_value(:other), do: "Other"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
