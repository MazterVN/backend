defmodule Sms.Telegram.CloudWareNotifierBot do
  use Telegram.Bot
  # Get the chat ID with /id command
  @impl Telegram.Bot
  def handle_update(
        %{
          "message" => %{
            "text" => "/id",
            "chat" => %{"id" => chat_id}
          }
        },
        token
      ) do
    send_message(token, chat_id, "Here is your chat ID: #{chat_id}")
  end

  @impl Telegram.Bot
  def handle_update(
        %{
          "message" => %{
            "text" => "/id@" <> _,
            "chat" => %{"id" => chat_id}
          }
        },
        token
      ) do
    send_message(token, chat_id, "Here is your group chat ID: #{chat_id}")
  end

  # Greeting with /start command
  @impl Telegram.Bot
  def handle_update(
        %{
          "message" => %{
            "text" => "/start",
            "chat" => %{"id" => chat_id, "first_name" => first_name}
          }
        },
        token
      ) do
    send_message(token, chat_id, "Hello #{first_name}! 👋")
  end

  def handle_update(_update, _token) do
    # ignore unknown updates

    :ok
  end

  @spec send_message(String.t(), String.t(), String.t()) :: {:ok, map()}
  defp send_message(token, chat_id, message) do
    Telegram.Api.request(token, "sendMessage",
      chat_id: chat_id,
      text: message
    )
  end

  @spec send_message(String.t()) :: {:ok, map()}
  def send_message(message) do
    token = Application.fetch_env!(:sms, :cloudware_notifier_bot_token) || raise "Missing token"

    chat_id =
      Application.fetch_env!(:sms, :cloudware_notifier_bot_chat_id) || raise "Missing chat ID"

    Telegram.Api.request(token, "sendMessage",
      chat_id: chat_id,
      text: message
    )
  end
end
