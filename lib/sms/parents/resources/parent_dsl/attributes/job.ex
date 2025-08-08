defmodule ParentApp.Resources.Parent.Dsl.Attributes.Job do
  @i18n_values [
    %{km: "មិនស្គាល់", en: "Unknown", value: :unknown},
    %{km: "កម្មករ", en: "Worker", value: :worker},
    %{km: "កសិករ", en: "Farmer", value: :farmer},
    %{km: "គ្រូបង្រៀន", en: "Teacher", value: :teacher},
    %{km: "គ្រូពេទ្យ", en: "Doctor", value: :doctor},
    %{km: "ចុងភៅ", en: "Chef", value: :chef},
    %{km: "ជាងកញ្ចក់", en: "Glass Cutter", value: :glass_cutter},
    %{km: "ជាងដេរ", en: "Tailor", value: :tailor},
    %{km: "ជាងកាត់សក់", en: "Barber", value: :barber},
    %{km: "ជាងចម្លាក់", en: "Sculptor", value: :sculptor},
    %{km: "ជាងភ្លើង", en: "Electrician", value: :electrician},
    %{km: "ជាងមាស", en: "Goldsmith", value: :goldsmith},
    %{km: "ជាងធ្វើម៉ូតូ", en: "Motor Mechanician", value: :motor_mechanician},
    %{km: "ជាងសាឡន", en: "Salon", value: :salon},
    %{km: "ជាងសោរ", en: "Locksmith", value: :locksmith},
    %{km: "ជាងសំណង់", en: "Construction Worker", value: :construction_worker},
    %{km: "ជាងអ៊ុតសក់", en: "Hairdresser", value: :hairdresser},
    %{km: "ទាហាន", en: "Soldier", value: :soldier},
    %{km: "បុគ្គលិកក្រុមហ៊ុនឯកជន", en: "Employee", value: :employee},
    %{km: "បុគ្គលិកធនាគារ", en: "Bank Employee", value: :bank_employee},
    %{km: "ប៉ូលីស", en: "Police Officer", value: :police_officer},
    %{km: "អ្នកសារព័ត៌មាន", en: "Journalist", value: :journalist},
    %{km: "មន្រ្តីរាជការ", en: "Civil Servants", value: :civil_servants},
    %{km: "មរណភាព", en: "Death", value: :death},
    %{km: "មេការសន្តិសុខ", en: "Security Chief", value: :security_chief},
    %{km: "មេផ្ទះ", en: "Housewife", value: :housewife},
    %{km: "អ្នករត់ម៉ូតូ", en: "Motor Driver", value: :motor_driver},
    %{km: "អ្នករត់តាក់ស៊ី", en: "Taxi Driver", value: :taxi_driver},
    %{km: "លក់ដូរ", en: "Seller", value: :seller},
    %{km: "សន្តិសុខ", en: "Security Staff", value: :security},
    %{km: "ជំនួញផ្ទាល់ខ្លួន", en: "Personal Business", value: :personal_business},
    %{km: "អ្នកធ្វើចំការ", en: "Planter", value: :planter},
    %{km: "អ្នកបើកឡាន", en: "Driver", value: :driver},
    %{km: "អ្នកបោកអ៊ុត", en: "Laundry", value: :laundry},
    %{km: "បុគ្គលិកកាស៊ីណូ", en: "Casino Staff", value: :casino_staff}
  ]

  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :parent_job
  def graphql_input_type(_), do: :parent_job

  def graphql_describe_enum_value(:seller), do: "Seller"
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
