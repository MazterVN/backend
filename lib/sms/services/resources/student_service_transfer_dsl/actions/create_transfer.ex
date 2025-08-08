defmodule ServiceApp.Resources.StudentServiceTransfer.Dsl.Actions.CreateTransfer do
  alias Ash.ActionInput
  alias Sms.Util.Ash.GeneralError
  alias GradeScoreApp.Resources.GradeScore
  alias ServiceApp.Resources.StudentServiceTransfer
  alias ServiceApp.Resources.StudentService
  alias Ash.Resource.Actions.Implementation
  use Ash.Reactor
  use Sms.Util.Ash.ReactorGenericAction

  input(:from_id)
  input(:transfer_date)
  input(:service_detail_id)

  read_one :get_source, StudentService, :read_by_id do
    inputs(%{id: input(:from_id)})
    fail_on_not_found?(true)
  end

  ash_step :validate_source do
    argument :source_service_detail_id, result(:get_source, [:service_detail_id])
    argument :destination_service_detail_id, input(:service_detail_id)

    run fn input, context ->
      if input.source_service_detail_id == input.destination_service_detail_id do
        {:error,
         %GeneralError{message: "Source and destination service detail id must be different"}}
      else
        {:ok, input}
      end
    end
  end

  load(:source_scores, result(:get_source), value(:scores))

  transaction(:in_transaction, [StudentServiceTransfer, StudentService, GradeScore]) do
    create :copy_source, StudentService, :create do
      inputs(%{
        is_active: value(true),
        shift_type: result(:get_source, [:shift_type]),
        note: result(:get_source, [:note]),
        student_id: result(:get_source, [:student_id]),
        study_year_id: result(:get_source, [:study_year_id]),
        service_detail_id: input(:service_detail_id),
        service_type_id: result(:get_source, [:service_type_id])
      })
    end

    update :update_source, StudentService, :update do
      initial(result(:get_source))

      inputs(%{
        is_active: value(false)
      })
    end

    create :create_transfer, StudentServiceTransfer, :create do
      inputs(%{
        from_id: input(:from_id),
        to_id: result(:copy_source, [:id]),
        transfer_date: input(:transfer_date)
      })
    end

    ash_step :source_scores_to_inputs do
      argument :scores, result(:source_scores, [:scores])
      argument :destination_student_service_id, result(:copy_source, [:id])

      run fn input, _ ->
        attrs =
          Ash.Resource.Info.attributes(GradeScoreApp.Resources.GradeScore)
          |> Enum.map(&Map.get(&1, :name))
          |> Enum.reject(&(&1 in [:inserted_at, :updated_at, :deleted_at, :id]))

        scores =
          Enum.map(input.scores, fn score ->
            score
            |> Map.take(attrs)
            |> Map.put(:student_service_id, input.destination_student_service_id)
          end)

        {:ok, scores}
      end
    end

    bulk_create :copy_source_scores, GradeScore, :create do
      initial(result(:source_scores_to_inputs))
      return_errors?(true)
    end

    return(:create_transfer)
  end

  return(:in_transaction)
end
