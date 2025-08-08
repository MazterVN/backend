defmodule ServiceApp.Resources.StudentServiceLog.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "ឈប់រៀន",
      en: "Drop",
      value: :drop
    },
    %{
      km: "ចូលរៀន",
      en: "Register",
      value: :register
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :service_log_type
  def graphql_input_type(_), do: :service_log_type

  def graphql_describe_enum_value(:drop), do: "Drop"
  def graphql_describe_enum_value(:register), do: "Register"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
