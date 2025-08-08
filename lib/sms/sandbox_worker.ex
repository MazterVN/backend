defmodule Sms.SandboxWorker do
  use GenServer

  def start_link(opts) do
    env = opts[:env] || Application.get_env(:sms, :env)
    GenServer.start_link(__MODULE__, env, name: __MODULE__)
  end

  def init(:dev) do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(Sms.Repo, ownership_timeout: :infinity)
    Ecto.Adapters.SQL.Sandbox.mode(Sms.Repo, {:shared, self()})
    {:ok, []}
  end

  def init(_) do
    {:ok, []}
  end

  def checkin do
    GenServer.call(__MODULE__, :checkin)
  end

  def allow do
    GenServer.call(__MODULE__, :allow)
  end

  def handle_call(:checkin, _from, state) do
    Ecto.Adapters.SQL.Sandbox.checkin(Sms.Repo)
    {:reply, :ok, state}
  end

  def handle_call(:allow, {caller_pid, _}, state) do
    Ecto.Adapters.SQL.Sandbox.allow(Sms.Repo, self(), caller_pid)
    {:reply, :ok, state}
  end
end
