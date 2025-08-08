defmodule Sms.Telegram.NotifyBot do
  use Telegram.Bot
  alias AccountApp.Resources.User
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

  # Open from deep link with /start command `https://t.me/botName?start=base64_string_as_additional_data`
  @impl Telegram.Bot
  def handle_update(
        %{
          "message" => %{
            "text" => "/start " <> base64_string,
            "chat" => %{"id" => chat_id}
          }
        },
        token
      ) do
    with {:ok, id} <- Base.decode64(base64_string),
         {:ok, resource} <- User.edit(id),
         {:ok, _updated_resource} <- User.update_telegram_chat_id(resource, "#{chat_id}") do
      send_message(token, chat_id, "Update successful...!")
    else
      :error ->
        send_message(token, chat_id, "Something went wrong...!")

      {:error, _} ->
        send_message(token, chat_id, "Something went wrong...!")
    end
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

  @spec send_message(String.t(), String.t()) :: {:ok, map()}
  def send_message(chat_id, message) do
    token = Application.fetch_env!(:sms, :notify_bot_token) || raise "Missing token"

    Telegram.Api.request(token, "sendMessage",
      chat_id: chat_id,
      text: message
    )
  end
end
