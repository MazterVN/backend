defmodule Sms.Telegram.BotManager do
  def get_commands() do
    # Call the Telegram API to get the commands
    {:ok, commands} = Telegram.Api.request(get_token(), "getMyCommands")
    commands
  end

  def clear_commands() do
    Telegram.Api.request(get_token(), "deleteMyCommands")
  end

  @spec set_append_command(command: String.t(), description: String.t()) :: {:ok, boolean}
  def set_append_command(command, description \\ "") do
    all_commands = get_commands() ++ [%{command: command, description: description}]

    Telegram.Api.request(get_token(), "setMyCommands", commands: all_commands)
  end

  @spec get_token(atom()) :: String.t() | nil
  defp get_token(bot_token \\ :notify_bot_token) do
    Application.get_env(:sms, bot_token)
  end
end
