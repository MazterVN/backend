defmodule ServiceApp.Resources.StudentService.Dsl.Actions.BatchUpgrade do
  alias ServiceApp.Resources.StudentService
  use Ash.Reactor
  use Sms.Util.Ash.ReactorGenericAction

  input(:student_service_ids)
  input(:study_year_id)
  input(:service_detail_id)
  input(:service_type_id)
  input(:shift_type)
  input(:note)

  read :get_student_services, StudentService, :read_by_ids do
    inputs(%{ids: input(:student_service_ids)})
  end

  ash_step :build_inputs do
    argument :student_services, result(:get_student_services)
    argument :study_year_id, input(:study_year_id)
    argument :service_detail_id, input(:service_detail_id)
    argument :service_type_id, input(:service_type_id)
    argument :shift_type, input(:shift_type)
    argument :note, input(:note)

    run fn input, _ ->
      inputs =
        input.student_services
        |> Enum.map(fn ss ->
          %{
            student_id: ss.student_id,
            study_year_id: input.study_year_id,
            service_detail_id: input.service_detail_id,
            service_type_id: input.service_type_id,
            shift_type: input.shift_type,
            note: input.note,
            is_active: true
          }
        end)

      {:ok, inputs}
    end
  end

  transaction(:in_transaction, [StudentService]) do
    bulk_create :create_student_services, StudentService, :create do
      initial(result(:build_inputs))
      upsert_identity(:unique)
      upsert_fields([:student_id, :study_year_id, :service_detail_id])
      return_errors?(true)
    end
  end

  ash_step :finalize do
    wait_for([:in_transaction])

    run fn _, _ ->
      {:ok, true}
    end
  end

  return(:finalize)
end
