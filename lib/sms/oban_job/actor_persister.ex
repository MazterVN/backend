defmodule ObanJob.ActorPersister do
  @moduledoc false
  use AshOban.ActorPersister
  alias AccountApp.Resources.User

  def store(%User{id: id, active: active, __metadata__: %{args: args}}) do
    %{"id" => id, "active" => active, "args" => args}
  end

  def store(%User{id: id, active: active}) do
    %{"id" => id, "active" => active, "args" => %{}}
  end

  def lookup(%{"active" => _active, "id" => id, "args" => args}) do
    actor =
      User.get_one!(id)
      |> Ash.Resource.put_metadata(:args, args)

    {:ok, actor}
  end

  def lookup(%{"active" => _active, "id" => id}) do
    actor =
      User.get_one!(id)
      |> Ash.Resource.put_metadata(:args, %{})

    {:ok, actor}
  end

  def lookup(nil), do: {:ok, nil}
end
