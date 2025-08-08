defmodule VersionApp.Resources.Version.Dsl.Attributes.Platform do
  @i18n_values [
    %{
      km: "Backend API",
      en: "Backend API",
      value: :backend_api
    },
    %{
      km: "Web Admin",
      en: "Web Admin",
      value: :web_admin
    },
    %{
      km: "IOS",
      en: "IOS",
      value: :ios
    },
    %{
      km: "Android",
      en: "Android",
      value: :android
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :platform_type
  def graphql_input_type(_), do: :platform_input

  def graphql_describe_enum_value(:backend_api), do: "Backend API"
  def graphql_describe_enum_value(:web_admin), do: "Web Admin"
  def graphql_describe_enum_value(:ios), do: "IOS"
  def graphql_describe_enum_value(:android), do: "Android"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
