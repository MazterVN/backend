defmodule ServiceApp.Resources.StudentService.Dsl.Actions.ExportStudentProfile do
  alias ServiceApp.Resources.StudentService
  alias Sms.Util.Ash.Oban
  alias Sms.Util
  use Ash.Resource.Actions.Implementation

  def run(input, _opts, context) do
    actor = Util.context_actor(context)

    input_context =
      Map.get(input, :context, %{})
      |> Map.drop([:private])

    arguments =
      input
      |> Map.get(:arguments, %{})
      |> Map.put(:context, input_context)

    Oban.run_trigger(
      StudentService,
      :export_student_profile_job,
      actor: actor,
      action_arguments: arguments
    )

    Sms.Telegram.NotifyBot.send_message(
      actor.telegram_chat_id,
      "សូមមេត្តារង់ចាំការទាញយកឯកសាររបស់អ្នក"
    )

    {:ok, true}
  end
end
