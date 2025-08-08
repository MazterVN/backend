defmodule ServiceApp.Resources.StudentService.Dsl.Actions.FillEnrollmentDraft do
  use Ash.Reactor
  alias StudentApp.Resources.EnrollmentParentDraft
  alias StudentApp.Resources.StudentAddress
  alias ParentApp.Resources.Parent
  alias StudentApp.Resources.EnrollmentAddressDraft
  alias Sms.Util
  alias Ash.UUID
  alias StudentApp.Resources.EnrollmentStudentDraft
  alias StudentApp.Resources.Student
  use Sms.Util.Ash.ReactorGenericAction
  @editable [nil, "", "-", "_", "unknown", "n/a", "N/A", :unknown]

  input(:student_service_id)

  read_one :student, Student, :read_by_student_service_id do
    inputs(%{student_service_id: input(:student_service_id)})
    load(value([:pob_address, :current_address, :parents]))
  end

  ash_step :students do
    argument :student, result(:student)

    run fn input, _ ->
      student =
        input
        |> Map.get(:student, %{})
        |> Map.take(Util.resource_to_attributes(Student))

      student = %EnrollmentStudentDraft{
        id: UUID.generate(),
        name: student[:name],
        latin: student[:latin],
        dob: student[:dob],
        gender: student[:gender],
        tel: student[:tel],
        email: student[:email],
        facebook: student[:facebook],
        line_id: student[:line_id],
        name_editable: student[:name] in @editable,
        latin_editable: student[:latin] in @editable,
        dob_editable: student[:dob] in @editable,
        gender_editable: student[:gender] in @editable,
        tel_editable: student[:tel] in @editable,
        email_editable: student[:email] in @editable,
        facebook_editable: student[:facebook] in @editable,
        line_id_editable: student[:line_id] in @editable
      }

      {:ok, [student]}
    end
  end

  ash_step :addresses do
    argument :pob_address, result(:student, [:pob_address])
    argument :current_address, result(:student, [:current_address])

    run fn input, _ ->
      addresses =
        [input.pob_address, input.current_address]
        |> Enum.reject(&is_nil(&1))
        |> Enum.map(&Map.take(&1, Util.resource_to_attributes(StudentAddress)))
        |> Enum.map(fn address ->
          %EnrollmentAddressDraft{
            id: UUID.generate(),
            type: address[:type],
            village_id_editable: address[:village_id] in @editable,
            village_id: address[:village_id]
          }
        end)

      {:ok, addresses}
    end
  end

  ash_step :parents do
    argument :parents, result(:student, [:parents])

    run fn input, _ ->
      parents =
        input
        |> Map.get(:parents, [])
        |> Enum.map(&Map.take(&1, Util.resource_to_attributes(Parent)))
        |> Enum.map(fn parent ->
          %EnrollmentParentDraft{
            id: UUID.generate(),
            job: parent[:job],
            name: parent[:name],
            latin: parent[:latin],
            tel: parent[:tel],
            type: parent[:type],
            name_editable: parent[:name] in @editable,
            latin_editable: parent[:latin] in @editable,
            job_editable: parent[:job] in @editable,
            tel_editable: parent[:tel] in @editable,
            type_editable: parent[:type] in @editable
          }
        end)

      {:ok, parents}
    end
  end

  ash_step :finalize do
    argument :students, result(:students)
    argument :addresses, result(:addresses)
    argument :parents, result(:parents)

    run fn input, _ ->
      {:ok, input}
    end
  end

  return(:finalize)
end
