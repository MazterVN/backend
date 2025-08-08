defmodule Sms.Resources.Dsl.Attributes.S3Bucket do
  @i18n_values [
    %{
      km: "pks-nas",
      en: "pks-nas",
      folder: "homes-backup/@DH-PKS/0/",
      value: :"pks-nas"
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :s3_bucket
  def graphql_input_type(_), do: :s3_bucket

  def graphql_describe_enum_value(:"pks-nas"), do: "pks-nas"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
