defmodule AttendanceApp.Resources.StudentAttendance.Dsl.Attributes.Type do
  @i18n_values [
    %{
      km: "អវត្តមាន (មិនមានការអនុញ្ញាត)",
      en: "Absent (without permission)",
      value: :absent
    },
    %{
      km: "អវត្តមាន (មានការអនុញ្ញាត)",
      en: "Absent (Excused)",
      value: :absent_excused
    },
    %{
      km: "វត្តមាន",
      en: "Present",
      value: :present
    },
    %{
      km: "វត្តមាន (យឺត)",
      en: "Present (Late)",
      value: :present_late
    }
  ]
  # @values refer to the values of the enum
  use Ash.Type.Enum,
    values: Enum.map(@i18n_values, & &1[:value])

  def i18n_values, do: @i18n_values
  def graphql_type(_), do: :attendance_type
  def graphql_input_type(_), do: :attendance_type

  def graphql_describe_enum_value(:absent), do: "Absent (without permission)"
  def graphql_describe_enum_value(:absent_excused), do: "Absent (Excused)"
  def graphql_describe_enum_value(:present), do: "Present"
  def graphql_describe_enum_value(:present_late), do: "Present (Late)"
  def graphql_describe_enum_value(_), do: "Unknown"

  def localized_values(language) do
    Enum.map(@i18n_values, &%{text: &1[language], value: &1[:value]})
  end

  def localized_value(value, language) do
    (Enum.find(@i18n_values, &(&1[:value] == value)) || %{})
    |> Map.get(language, "Unknown")
  end
end
