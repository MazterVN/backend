defmodule SmsApp.Resources.LocalizedType.Dsl.Actions.SeedType do
  alias SmsApp.Resources.LocalizedType
  require Ash.Query
  alias Sms.Util
  alias Sms.Resources.Dsl.Attributes.Gender, as: GenderType
  alias ServiceApp.Resources.Service.Dsl.Attributes.Type, as: ServiceType
  alias AshGraphql.Types.ImagePropertyUseWith, as: ImagePropertyUseWithType
  alias AshGraphql.Types.CurrencySymbol, as: CurrencySymbolType
  alias AshGraphql.Types.IntervalMode, as: IntervalModeType
  alias Sms.Resources.Dsl.Attributes.S3Bucket, as: S3BucketType
  alias ContactApp.Resources.Contact.Dsl.Attributes.Type, as: ContactType
  alias AddressApp.Resources.Dsl.Attributes.Type, as: AddressType
  alias AshGraphql.Types.ShiftType, as: ShiftType
  alias ServiceApp.Resources.StudentServiceLog.Dsl.Attributes.Type, as: StudentServiceLogType
  alias CMSApp.Resources.Blog.Dsl.Attributes.BlogCategory, as: BlogCategoryType
  alias CMSApp.Resources.Blog.Dsl.Attributes.BlogCompartment, as: BlogCompartmentType
  alias ParentApp.Resources.Parent.Dsl.Attributes.Type, as: ParentType
  alias ParentApp.Resources.Parent.Dsl.Attributes.Job, as: JobType
  alias AshGraphql.Types.EmployeeRole, as: EmployeeRoleType
  alias TimetableApp.Resources.TimetableEmployee.Dsl.Attributes.Type, as: TimetableEmployeeType
  alias VersionApp.Resources.Version.Dsl.Attributes.Platform, as: PlatformType
  alias AttendanceApp.Resources.StudentAttendance.Dsl.Attributes.Type, as: AttendanceType
  alias AshGraphql.Types.Language, as: LanguageType
  alias AshGraphql.Types.ExamType, as: ExamType
  alias MediaApp.Resources.Attachment.Dsl.Attributes.Type, as: AttachmentType
  alias StudentApp.Resources.Enrollment.Dsl.Attributes.State, as: EnrollmentStateType

  alias StudentApp.Resources.EnrollmentSettingDestination.Dsl.Attributes.AcademicDiscipline,
    as: AcademicDisciplineType

  use Ash.Resource.Actions.Implementation

  def run(_input, _opts, context) do
    actor = Util.context_actor(context)

    load_inputs()
    |> Enum.each(&LocalizedType.create_related_upsert(&1, actor: actor))

    {:ok, true}
  end

  defp load_inputs() do
    genders = do_load_inputs(GenderType.i18n_values(), :gender_type)
    service_types = do_load_inputs(ServiceType.i18n_values(), :service_type)

    currency_symbol_types =
      do_load_inputs(CurrencySymbolType.i18n_values(), :currency_symbol_type)

    image_property_use_with_types =
      do_load_inputs(ImagePropertyUseWithType.i18n_values(), :image_property_use_with_type)

    interval_mode_types = do_load_inputs(IntervalModeType.i18n_values(), :interval_mode_type)
    contact_types = do_load_inputs(ContactType.i18n_values(), :contact_type)
    s3_bucket_types = do_load_inputs(S3BucketType.i18n_values(), :s3_bucket_type)
    address_types = do_load_inputs(AddressType.i18n_values(), :address_type)
    shift_types = do_load_inputs(ShiftType.i18n_values(), :shift_type)

    student_service_log_types =
      do_load_inputs(StudentServiceLogType.i18n_values(), :student_service_log_type)

    blog_category_types = do_load_inputs(BlogCategoryType.i18n_values(), :blog_category_type)

    blog_compartment_types =
      do_load_inputs(BlogCompartmentType.i18n_values(), :blog_compartment_type)

    parent_types = do_load_inputs(ParentType.i18n_values(), :parent_type)
    job_types = do_load_inputs(JobType.i18n_values(), :job_type)
    employee_role_types = do_load_inputs(EmployeeRoleType.i18n_values(), :employee_role_type)

    timetable_employee_types =
      do_load_inputs(TimetableEmployeeType.i18n_values(), :timetable_employee_type)

    platform_types = do_load_inputs(PlatformType.i18n_values(), :platform_type)
    attendance_types = do_load_inputs(AttendanceType.i18n_values(), :attendance_type)
    language_types = do_load_inputs(LanguageType.i18n_values(), :language_type)
    exam_types = do_load_inputs(ExamType.i18n_values(), :exam_type)
    attachment_types = do_load_inputs(AttachmentType.i18n_values(), :attachment_type)

    academic_discipline_types =
      do_load_inputs(AcademicDisciplineType.i18n_values(), :academic_discipline_type)

    enrollment_state_types =
      do_load_inputs(EnrollmentStateType.i18n_values(), :enrollment_state_type)

    bucket_folder_types = load_bucket_folder_inputs()

    genders ++
      service_types ++
      currency_symbol_types ++
      image_property_use_with_types ++
      interval_mode_types ++
      s3_bucket_types ++
      bucket_folder_types ++
      contact_types ++
      address_types ++
      shift_types ++
      student_service_log_types ++
      blog_category_types ++
      blog_compartment_types ++
      parent_types ++
      job_types ++
      employee_role_types ++
      timetable_employee_types ++
      platform_types ++
      attendance_types ++
      language_types ++
      exam_types ++
      attachment_types ++
      academic_discipline_types ++
      enrollment_state_types
  end

  defp do_load_inputs(i18n_values, namespace) do
    i18n_values
    |> Enum.map(fn
      %{en: en, km: km, value: value} ->
        # %{value: value, en: en, km: km, namespace: namespace}

        %{
          id: Util.to_atom!("#{value}_#{namespace}"),
          value: value,
          namespace: namespace,
          language: :km,
          name: "Master Record",
          localized_types: [
            %{
              id: Util.to_atom!("#{value}_#{namespace}_km"),
              namespace: namespace,
              language: :km,
              name: km
            },
            %{
              id: Util.to_atom!("#{value}_#{namespace}_en"),
              namespace: namespace,
              language: :en,
              name: en
            }
          ]
        }

      _ ->
        nil
    end)
  end

  defp load_bucket_folder_inputs() do
    S3BucketType.i18n_values()
    |> Enum.map(&list_bucket_folder(&1[:value], &1[:folder]))
    |> List.flatten()
    |> Enum.map(&do_load_bucket_folder_i18n_values_inputs/1)
    |> List.flatten()
  end

  defp do_load_bucket_folder_i18n_values_inputs({bucket, folder}) do
    i18n_value = %{en: folder, km: folder, value: Util.to_atom!(folder)}
    do_load_inputs([i18n_value], to_namespace(bucket))
  end

  defp to_namespace(value) do
    value
    |> Util.to_string!()
    |> Recase.to_snake()
    |> Util.to_atom!()
  end

  defp list_bucket_folder(bucket, folder) do
    bucket = Util.to_string!(bucket)

    Sms.s3_list_folders(bucket, folder)
    |> Enum.map(&{bucket, &1})
  end
end
