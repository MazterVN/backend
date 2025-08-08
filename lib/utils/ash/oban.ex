defmodule Sms.Util.Ash.Oban do
  require Ash.Query
  alias Ash.Query
  def run_trigger(resource, trigger, opts \\ [])
  @spec run_trigger(Ash.Resource.record(), atom(), keyword()) :: :ok
  def run_trigger(%_resource{} = record, trigger, opts) do
    AshOban.run_trigger(
      record,
      trigger,
      opts
    )

    :ok
  end

  @spec run_trigger(Ash.Resource.t(), atom(), keyword()) :: :ok
  def run_trigger(resource, trigger, opts) do
    actor = opts[:actor]

    record =
      resource
      |> Query.limit(1)
      |> Ash.read_one!(actor: actor)

    AshOban.run_trigger(
      record,
      trigger,
      opts
    )

    :ok
  end
end
