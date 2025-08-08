defmodule MediaApp.Resources.Attachment.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "លិខិតណែនាំ",
      en: "Performance Improvement Letter",
      value: :performance_improvement_letter
    },
    %{
      km: "លិខិតព្រមាន",
      en: "Warning letter",
      value: :warning_letter
    },
    %{
      km: "កិច្ចសន្យា",
      en: "Contract",
      value: :contract
    },
    %{
      km: "ឯកសារផ្សេងៗ",
      en: "Other",
      value: :other
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :attachment_type
  def graphql_input_type(_), do: :attachment_type_input

  def graphql_describe_enum_value(:performance_improvement_letter),
    do: "Performance Improvement Letter"

  def graphql_describe_enum_value(:warning_letter), do: "Warning letter"
  def graphql_describe_enum_value(:contract), do: "Contract"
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
