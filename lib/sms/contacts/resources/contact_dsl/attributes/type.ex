defmodule ContactApp.Resources.Contact.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "ហ្វេសប៊ូក",
      en: "Facebook",
      value: :facebook
    },
    %{
      km: "តេឡេក្រាម",
      en: "Telegram",
      value: :telegram
    },
    %{
      km: "Twitter",
      en: "Twitter",
      value: :twitter
    },
    %{
      km: "ឡាញ",
      en: "Line",
      value: :line
    },
    %{
      km: "លេខទូរស័ព្ទ",
      en: "Phone Number",
      value: :tel
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :contact_type
  def graphql_input_type(_), do: :contact_type

  def graphql_describe_enum_value(:facebook), do: "Facebook"
  def graphql_describe_enum_value(:twitter), do: "Twitter"
  def graphql_describe_enum_value(:line), do: "Line"
  def graphql_describe_enum_value(:tel), do: "Phone Number"
  def graphql_describe_enum_value(_), do: nil

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    @i18n_values
    |> Enum.find(&(&1[:value] == value))
    |> Map.get(language, "Unknown")
  end
end
