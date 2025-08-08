defmodule Sms.Resources.Dsl.Attributes.ReportFormat do
  @i18n_values [
    %{
      km: "PDF",
      en: "PDF",
      value: :pdf
    },
    %{
      km: "Microsoft Excel",
      en: "Microsoft Excel",
      value: :xlsx
    },
    %{
      km: "Microsoft Word",
      en: "Microsoft Word",
      value: :docx
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :report_format
  def graphql_input_type(_), do: :report_format_input

  def graphql_describe_enum_value(:pdf), do: "PDF"
  def graphql_describe_enum_value(:xlsx), do: "Microsoft Excel"
  def graphql_describe_enum_value(:docx), do: "Microsoft Word"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
