defmodule AshGraphql.Types.ImagePropertyUseWith do
  @i18n_values [
    %{
      km: "List",
      en: "List",
      value: :list
    },
    %{
      km: "Print Card",
      en: "Print Card",
      value: :print_card
    },
    %{
      km: "Print Info",
      en: "Print Info",
      value: :print_info
    },
    %{
      km: "Print Invoice",
      en: "Print Invoice",
      value: :print_invoice
    },
    %{
      km: "Transcript",
      en: "Transcript",
      value: :transcript
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :image_property_use_with
  def graphql_input_type(_), do: :image_property_use_with

  def graphql_describe_enum_value(:list), do: "List"
  def graphql_describe_enum_value(:print_card), do: "Print Card"
  def graphql_describe_enum_value(:print_info), do: "Print Info"
  def graphql_describe_enum_value(:print_invoice), do: "Print Invoice"
  def graphql_describe_enum_value(:transcript), do: "Transcript"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
