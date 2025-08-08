defmodule CMSApp.Resources.Blog.Dsl.Attributes.BlogCategory do
  @i18n_values [
    %{
      km: "សកម្មភាព",
      en: "Activity",
      value: :activity
    },
    %{
      km: "សេចក្តីជូនដំណឹង",
      en: "Announcement",
      value: :announcement
    },
    %{
      km: "អត្ថបទ",
      en: "Article",
      value: :article
    },
    %{
      km: "ព្រឹត្តិការ",
      en: "Event",
      value: :event
    },
    %{
      km: "ព័ត៌មាន",
      en: "News",
      value: :news
    },
    %{
      km: "វីដេអូ",
      en: "Video",
      value: :video
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :blog_category_enum
  def graphql_input_type(_), do: :blog_category_enum

  def graphql_describe_enum_value(:activity), do: "Activity"
  def graphql_describe_enum_value(:announcement), do: "Announcement"
  def graphql_describe_enum_value(:article), do: "Article"
  def graphql_describe_enum_value(:event), do: "Event"
  def graphql_describe_enum_value(:news), do: "News"
  def graphql_describe_enum_value(:video), do: "Video"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
