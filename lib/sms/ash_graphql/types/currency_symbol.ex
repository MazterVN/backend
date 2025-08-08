defmodule AshGraphql.Types.CurrencySymbol do
  @i18n_values [
    %{
      km: "KHR",
      en: "KHR",
      value: :khr
    },
    %{
      km: "USD",
      en: "USD",
      value: :usd
    },
    %{
      km: "THB",
      en: "THB",
      value: :thb
    },
    %{
      km: "VND",
      en: "VND",
      value: :vnd
    },
    %{
      km: "LAK",
      en: "LAK",
      value: :lak
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :currency_symbol
  def graphql_input_type(_), do: :currency_symbol

  def graphql_describe_enum_value(:khr), do: "Khmer Riel"
  def graphql_describe_enum_value(:usd), do: "United States Dollar"
  def graphql_describe_enum_value(:thb), do: "Thai Baht"
  def graphql_describe_enum_value(:vnd), do: "Vietnamese Dong"
  def graphql_describe_enum_value(:lak), do: "Laotian Kip"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
