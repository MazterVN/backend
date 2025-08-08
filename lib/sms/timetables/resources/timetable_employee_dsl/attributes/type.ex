defmodule TimetableApp.Resources.TimetableEmployee.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "គ្រូបង្គោល",
      en: "Default",
      value: :default
    },
    %{
      km: "ជំនួយការ",
      en: "Assistant",
      value: :assistant
    },
    %{
      km: "បណ្តោះអាសន្ន",
      en: "Temporary",
      value: :temporary
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :timetable_employee_type
  def graphql_input_type(_), do: :timetable_employee_type

  def graphql_describe_enum_value(:default), do: "Default"
  def graphql_describe_enum_value(:assistant), do: "Assistant"
  def graphql_describe_enum_value(:temporary), do: "Temporary"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
