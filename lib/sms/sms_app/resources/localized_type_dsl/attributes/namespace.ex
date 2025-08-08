defmodule SmsApp.Resources.LocalizedType.Dsl.Attributes.Namespace do
  use Ash.Type.Enum,
    values: [
      :gender_type,
      :service_type,
      :currency_symbol_type,
      :image_property_use_with_type,
      :interval_mode,
      :invoice_interval,
      :image_property_setting,
      :interval_mode_type,
      :contact_type,
      :s3_bucket_type,
      :pks_nas,
      :address_type,
      :shift_type,
      :student_service_log_type,
      :blog_category_type,
      :blog_compartment_type,
      :parent_type,
      :job_type,
      :employee_role_type,
      :timetable_employee_type,
      :platform_type,
      :attendance_type,
      :language_type,
      :exam_type,
      :attachment_type,
      :academic_discipline_type,
      :enrollment_state_type
    ]

  def graphql_type(_), do: :localized_type_namespace
  def graphql_input_type(_), do: :localized_type_namespace
end
