defmodule StudentApp.Resources.EnrollmentSettingDestination.Dsl.Attributes.AcademicDiscipline do
  @i18n_values [
    %{
      km: "ថ្នាក់សង្គម",
      en: "Social Studies",
      value: :social_studies
    },
    %{
      km: "ផ្សេងៗ",
      en: "Other",
      value: :other
    },
    %{
      km: "ថ្នាក់វិទ្យាសាស្រ្ត",
      en: "Science Studies",
      value: :science_studies
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :academic_discipline_type
  def graphql_input_type(_), do: :academic_discipline_type

  def graphql_describe_enum_value(:social_studies), do: "Social Studies"
  def graphql_describe_enum_value(:science_studies), do: "Science Studies"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
