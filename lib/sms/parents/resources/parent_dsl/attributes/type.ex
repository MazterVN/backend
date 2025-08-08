defmodule ParentApp.Resources.Parent.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "ម្ដាយ",
      en: "Mother",
      value: :mother
    },
    %{
      km: "ឪពុក",
      en: "Father",
      value: :father
    },
    %{
      km: "សាច់ញាតិ",
      en: "Relative",
      value: :relative
    },
    %{
      km: "លោកយាយ",
      en: "Grandma",
      value: :grandma
    },
    %{
      km: "លោកតា",
      en: "Grandfa",
      value: :grandpa
    },
    %{
      km: "លោកពូ",
      en: "Uncle",
      value: :uncle
    },
    %{
      km: "អ្នកមីង",
      en: "Aunt",
      value: :aunt
    },
    %{
      km: "បងប្រុស",
      en: "Brother",
      value: :brother
    },
    %{
      km: "បងស្រី",
      en: "Sister",
      value: :sister
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :parent_type
  def graphql_input_type(_), do: :parent_type

  def graphql_describe_enum_value(:mother), do: "Mother"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    @i18n_values
    |> Enum.find(&(&1[:value] == value))
    |> Map.get(language, "Unknown")
  end
end
