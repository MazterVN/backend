defmodule CMSApp.Resources.Blog.Dsl.Attributes.BlogCompartment do
  @i18n_values [
    %{
      km: "ផ្ទាំងដើម PKS Mobile",
      en: "PKS Mobile Home Page",
      value: :pks_mobile_home_page
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :blog_compartment_enum
  def graphql_input_type(_), do: :blog_compartment_enum

  def graphql_describe_enum_value(:pks_mobile_home_page), do: "PKS Mobile Home Page"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
