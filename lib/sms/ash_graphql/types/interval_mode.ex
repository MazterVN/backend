defmodule AshGraphql.Types.IntervalMode do
  @i18n_values [
    %{
      km: "មុន",
      en: "Before",
      value: :before
    },
    %{
      km: "បន្ទាប់",
      en: "After",
      value: :after
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :interval_mode
  def graphql_input_type(_), do: :interval_mode

  def graphql_describe_enum_value(:male), do: "Male"
  def graphql_describe_enum_value(:female), do: "Female"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
