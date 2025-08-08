defmodule AddressApp.Resources.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "ទីកន្លែងកំណើត",
      en: "Place of Birth",
      value: :pob
    },
    %{
      km: "ទីកន្លែងបច្ចុប្បន",
      en: "Current Address",
      value: :current
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :address_type
  def graphql_input_type(_), do: :address_type

  def graphql_describe_enum_value(:pob), do: "Place of Birth"
  def graphql_describe_enum_value(:current), do: "Current Address"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
