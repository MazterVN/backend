defmodule AshGraphql.Types.Language do
  @i18n_values [
    %{
      km: "ខ្មែរ",
      en: "Khmer",
      value: :km
    },
    %{
      km: "អង់គ្លេស",
      en: "English",
      value: :en
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :language
  def graphql_input_type(_), do: :language

  def graphql_describe_enum_value(:en), do: "English"
  def graphql_describe_enum_value(:km), do: "Khmer"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
