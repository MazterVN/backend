defmodule Sms.AshActionUtil do
  alias Ash.Query
  require Ash.Query
  alias Sms.Util

  @actor_opts_schema [
    actor: [
      type: :any,
      required: true,
      doc: "The actor to use when reading the resource."
    ]
  ]

  @action_opts_schema [
    action: [
      type: :atom,
      required: true,
      doc: "The actor to use when reading the resource."
    ]
  ]
  @create_action [
    create: [
      type: :atom,
      default: :create,
      doc: "The action to use when creating a record."
    ]
  ]
  @update_action [
    update: [
      type: :atom,
      default: :update,
      doc: "The action to use when updating a record."
    ]
  ]
  @destroy_action [
    destroy: [
      type: :atom,
      default: :destroy,
      doc: "The action to use when destroying a record."
    ]
  ]
  @remove_based_query [
    remove_based_query: [
      type: {:or, [{:struct, Ash.Query}, nil]},
      default: nil,
      doc: "Whether to destroy records that are not in the input."
    ]
  ]
  @bulk_create_upsert_opts_schema @create_action ++
                                    @update_action ++
                                    @destroy_action ++
                                    @remove_based_query ++
                                    @actor_opts_schema
  @destroy_transaction_opts_schema @destroy_action ++ @remove_based_query ++ @actor_opts_schema
  @create_update_transaction_opts_schema @create_action ++ @update_action ++ @actor_opts_schema

  @type actor_opts() :: [unquote(Spark.Options.option_typespec(@actor_opts_schema))]
  @type opts() :: [unquote(Spark.Options.option_typespec(@bulk_create_upsert_opts_schema))]

  @spec bulk_create_upsert(Ash.Resource.t(), [Ash.Resource.record()], opts()) ::
          {:ok, [Ash.Resource.record()]} | no_return()
  @doc spark_opts: [{2, @bulk_create_upsert_opts_schema}]
  def bulk_create_upsert(resource, inputs, opts \\ []) do
    with {:ok, opts} <- Spark.Options.validate(opts, @bulk_create_upsert_opts_schema) do
      actor = Keyword.get(opts, :actor)
      destroy_action = Keyword.get(opts, :destroy)
      create_action = Keyword.get(opts, :create)
      update_action = Keyword.get(opts, :update)
      remove_based_query = Keyword.get(opts, :remove_based_query)
      input_ids = Enum.map(inputs, &get_id/1)

      {:ok, create_update_records} =
        create_update_transaction(resource, inputs,
          create: create_action,
          update: update_action,
          actor: actor
        )

      {:ok, destroy_records} =
        destroy_transaction(resource, input_ids,
          destroy: destroy_action,
          remove_based_query: remove_based_query,
          actor: actor
        )

      {:ok, create_update_records ++ destroy_records}
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        {:error, :invalid_opts}
    end
  end

  @type destroy_transaction_opts() :: [
          unquote(Spark.Options.option_typespec(@destroy_transaction_opts_schema))
        ]
  @spec destroy_transaction(Ash.Resource.t(), [String.t()], destroy_transaction_opts()) ::
          {:ok, [Ash.Resource.record()]} | no_return()
  defp destroy_transaction(resource, input_ids, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @destroy_transaction_opts_schema) do
      actor = Keyword.get(opts, :actor)
      destroy_action = Keyword.get(opts, :destroy)
      remove_based_query = Keyword.get(opts, :remove_based_query)

      if remove_based_query do
        Ash.DataLayer.transaction(resource, fn ->
          # Get existing records
          existing_records = fetch_based_records(remove_based_query, actor: actor)

          # Get missing records
          missing_records = Enum.reject(existing_records, &(get_id(&1) in input_ids))

          results =
            delete_missing_records(missing_records, actor: actor, action: destroy_action)

          Enum.map(results, fn
            {record, _notification} -> record
            _ -> nil
          end)
          |> Enum.reject(&is_nil/1)
        end)
      else
        {:ok, []}
      end
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        {:ok, []}
    end
  end

  @type create_update_transaction_opts() :: [
          unquote(Spark.Options.option_typespec(@create_update_transaction_opts_schema))
        ]
  @spec create_update_transaction(
          Ash.Resource.t(),
          [Ash.Resource.record()],
          create_update_transaction_opts()
        ) ::
          {:ok, [Ash.Resource.record()]} | no_return()
  defp create_update_transaction(resource, inputs, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @create_update_transaction_opts_schema) do
      actor = Keyword.get(opts, :actor)
      create_action = Keyword.get(opts, :create)
      update_action = Keyword.get(opts, :update)

      Ash.DataLayer.transaction(resource, fn ->
        # Get existing records
        existing_records = fetch_existing_records(resource, inputs, actor: actor)
        existing_record_ids = Enum.map(existing_records, &get_id/1)

        # Split inputs into records to create and records to update
        {create_records, update_records} = split_records(inputs, existing_record_ids)
        # Create new records
        skip_unknown_inputs =
          create_records
          |> List.first()
          |> Util.param_keys()

        %Ash.BulkResult{records: create_results} =
          Ash.bulk_create!(create_records, resource, create_action,
            return_notifications?: true,
            return_errors?: true,
            return_records?: true,
            actor: actor,
            skip_unknown_inputs: skip_unknown_inputs
          )

        # Update existing records
        update_results =
          update_existing_records(update_records, existing_records,
            actor: actor,
            action: update_action
          )

        update_results =
          update_results
          |> Enum.map(fn
            {record, _notification} -> record
            _ -> nil
          end)
          |> Enum.reject(&is_nil/1)

        (create_results || []) ++ update_results
      end)
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        {:ok, []}
    end
  end

  @spec get_id(map()) :: String.t() | nil
  defp get_id(%{id: id}), do: ci_string_value(id)
  defp get_id(%{"id" => id}), do: ci_string_value(id)
  defp get_id(_), do: nil

  @spec fetch_based_records(Ash.Query.t() | Ash.Resource.t(), actor_opts()) ::
          [Ash.Resource.record()] | Ash.Page.page() | no_return()
  defp fetch_based_records(query, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @actor_opts_schema) do
      actor = Keyword.get(opts, :actor)

      query
      |> Ash.read!(actor: actor)
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        []
    end
  end

  @spec fetch_existing_records(Ash.Resource.t(), [Ash.Resource.record()], actor_opts()) ::
          [Ash.Resource.record()] | Ash.Page.page() | no_return()
  defp fetch_existing_records(resource, inputs, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @actor_opts_schema),
         ids <- Enum.map(inputs, &get_id/1) do
      actor = Keyword.get(opts, :actor)

      resource
      |> Query.filter(id in ^ids)
      |> Ash.read!(actor: actor)
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        []
    end
  end

  @spec split_records([Ash.Resource.record()], [String.t()]) ::
          {list(Ash.Resource.record()), list(Ash.Resource.record())}
  defp split_records(inputs, existing_record_ids) do
    Enum.split_with(inputs, fn input -> get_id(input) not in existing_record_ids end)
  end

  @type update_existing_records_opts :: [
          unquote(Spark.Options.option_typespec(@actor_opts_schema ++ @action_opts_schema))
        ]
  @spec update_existing_records(
          [Ash.Resource.record()],
          [Ash.Resource.record()],
          update_existing_records_opts()
        ) ::
          [
            {Ash.Resource.record(), list(Ash.Notifier.Notification.t())}
            | no_return
          ]
  defp update_existing_records(records, existing_records, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @actor_opts_schema ++ @action_opts_schema) do
      actor = Keyword.get(opts, :actor)
      action = Keyword.get(opts, :action)

      Enum.map(records, fn record ->
        existing_record = Enum.find(existing_records, &(ci_string_value(&1.id) == get_id(record)))

        skip_unknown_inputs =
          record
          |> Util.param_keys()

        existing_record
        |> Ash.Changeset.for_update(
          action,
          record,
          actor: actor,
          skip_unknown_inputs: skip_unknown_inputs
        )
        |> Ash.update!(return_notifications?: true)
      end)
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        []
    end
  end

  @type delete_missing_records_opts :: [
          unquote(Spark.Options.option_typespec(@actor_opts_schema ++ @action_opts_schema))
        ]
  @spec delete_missing_records([Ash.Resource.record()], delete_missing_records_opts()) ::
          [
            :ok
            | {Ash.Resource.record(), list(Ash.Notifier.Notification.t())}
            | no_return
          ]
  defp delete_missing_records(missing_records, opts) do
    with {:ok, opts} <- Spark.Options.validate(opts, @actor_opts_schema ++ @action_opts_schema) do
      actor = Keyword.get(opts, :actor)
      action = Keyword.get(opts, :action)

      Enum.map(missing_records, fn record ->
        record
        |> Ash.Changeset.for_destroy(action)
        |> Ash.destroy!(return_notifications?: true, return_destroyed?: true, actor: actor)
      end)
    else
      {:error, error} ->
        raise "An error occurred: #{inspect(error)}"

      _ ->
        []
    end
  end

  @spec ci_string_value(Ash.CiString.t() | String.t()) :: String.t()
  def ci_string_value(%Ash.CiString{string: string}), do: Util.to_string!(string)
  def ci_string_value(string), do: Util.to_string!(string)
end
