defmodule AshGraphql.Types.EmployeeRole do
  @i18n_values [
    %{
      km: "នាយករង/នាយិការង",
      en: "Deputy Director",
      value: :deputy_director
    },
    %{
      km: "នាយិការង",
      en: "Deputy Director (F)",
      value: :deputy_director_f
    },
    %{
      km: "នាយករង",
      en: "Deputy Director (M)",
      value: :deputy_director_m
    },
    %{
      km: "បុគ្គលិកទីចាត់ការ",
      en: "Office staff",
      value: :office_staff
    },
    %{
      km: "ប្រធានផ្នែកភាសា",
      en: "Head of Language Department",
      value: :head_of_language_department
    },
    %{
      km: "គ្រូបង្រៀន",
      en: "Teacher",
      value: :teacher
    },
    %{
      km: "អ្នកបើកបររថយន្តដឹកសិស្ស",
      en: "Driver",
      value: :driver
    },
    %{
      km: "អ្នកសំអាត",
      en: "Cleaner",
      value: :cleaner
    },
    %{
      km: "អ្នកតាមឡាន",
      en: "Assistant Driver",
      value: :assistant_driver
    },
    %{
      km: "បុគ្គលិកសន្តិសុខ",
      en: "Security Staff",
      value: :security_staff
    },
    %{
      km: "អ្នកមើលថែទាំសិស្ស",
      en: "Student Caregiver",
      value: :student_caregiver
    },
    %{
      km: "ចុងភៅ",
      en: "Chef",
      value: :chef
    },
    %{
      km: "ជំនួយការចុងភៅ",
      en: "Assistant Chef",
      value: :assistant_chef
    },
    %{
      km: "អ្នកលក់ដូរ",
      en: "Saler",
      value: :saler
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_input_type(_), do: :employee_role
  def graphql_type(_), do: :employee_role

  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
