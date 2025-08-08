defmodule StudentApp.Resources.Enrollment.Dsl.Attributes.State do
  @i18n_values [
    %{
      km: "រង់ចាំ",
      en: "Pending",
      value: :pending
    },
    %{
      km: "កំពុងដំណើរការ",
      en: "Processing",
      value: :processing
    },
    %{
      km: "បានដំណើរការ",
      en: "Processed",
      value: :processed
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :enrollment_state_type
  def graphql_input_type(_), do: :enrollment_state_type

  def graphql_describe_enum_value(:pending), do: "Pending"
  def graphql_describe_enum_value(:processing), do: "Processing"
  def graphql_describe_enum_value(:processed), do: "Processed"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
