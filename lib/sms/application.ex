defmodule Sms.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    bots = [notify_bot_config(), cloudware_bot_config()]

    children = [
      SmsWeb.Telemetry,
      Sms.Repo,
      {DNSCluster, query: Application.get_env(:sms, :dns_cluster_query) || :ignore},
      {Oban,
       AshOban.config(
         Application.fetch_env!(:sms, :ash_domains),
         Application.fetch_env!(:sms, Oban)
       )},
      {Phoenix.PubSub, name: Sms.PubSub},
      # Start a worker by calling: Sms.Worker.start_link(arg)
      # {Sms.Worker, arg},
      # Start to serve requests, typically the last entry
      SmsWeb.Endpoint,
      {Absinthe.Subscription, SmsWeb.Endpoint},
      AshGraphql.Subscription.Batcher,
      {Telegram.Webhook, config: webhook_config(), bots: bots},
      {Sms.Auth.Auth0Strategy,
       [
         first_fetch_sync: true
       ]},
      Sms.StartUpWorker
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Sms.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp webhook_config() do
    [
      host: Application.fetch_env!(:sms, :webhook_host),
      port: Application.fetch_env!(:sms, :webhook_port),
      local_port: Application.fetch_env!(:sms, :webhook_local_port)
    ]
  end

  defp notify_bot_config() do
    {Sms.Telegram.NotifyBot,
     [
       token: Application.fetch_env!(:sms, :notify_bot_token),
       max_bot_concurrency: Application.fetch_env!(:sms, :max_bot_concurrency)
     ]}
  end

  defp cloudware_bot_config() do
    {Sms.Telegram.CloudWareNotifierBot,
     [
       token: Application.fetch_env!(:sms, :cloudware_notifier_bot_token),
       max_bot_concurrency: Application.fetch_env!(:sms, :max_bot_concurrency)
     ]}
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    SmsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
