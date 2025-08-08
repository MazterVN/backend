defmodule Sms do
  @moduledoc """
  Sms keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """
  require Ash.Query
  alias Sms.Util
  alias AccountApp.Resources.User
  alias ExAws.S3
  alias Plug.Conn
  import Sms.Util, only: [param_keys: 1]
  @ets_user_preferences :user_preferences
  @ets_query_preferences :query_preferences
  def actor() do
    actor_id =
      System.get_env("SMS_ACTOR_ID") ||
        raise """
        environment variable SMS_ACTOR_ID is missing.
        """

    AccountApp.Resources.User.get_one!(actor_id,
      context: %{private: %{ash_authentication?: true}}
    )
  end

  def s3_copy_file(source_uri) do
    dest_bucket = Application.get_env(:sms, :bucket)
    dest_folder = "uploads/"

    {source_bucket, source_key} = extract_s3_uri(source_uri)
    dest_folder = dest_folder <> Ash.UUID.generate() <> "-" <> Path.basename(source_key)

    S3.put_object_copy(dest_bucket, dest_folder, source_bucket, source_key)
    |> ExAws.request!()

    dest_uri = "s3://" <> dest_bucket <> "/" <> dest_folder
    {source_uri, dest_uri}
  end

  def s3_copy_files(source_uris) do
    dest_bucket = Application.get_env(:sms, :bucket)
    dest_folder = "uploads/"

    Enum.map(source_uris, fn key ->
      {source_bucket, source_key} = extract_s3_uri(key)
      dest_folder = dest_folder <> Ash.UUID.generate() <> "-" <> Path.basename(source_key)

      S3.put_object_copy(dest_bucket, dest_folder, source_bucket, source_key)
      |> ExAws.request!()

      source_uri = key
      dest_uri = "s3://" <> dest_bucket <> "/" <> dest_folder
      {source_uri, dest_uri}
    end)
  end

  defp extract_s3_uri(uri) do
    [_protocol, bucket_and_key] = String.split(uri, "://")
    [bucket | key_parts] = String.split(bucket_and_key, "/")
    key = Enum.join(key_parts, "/")
    {bucket, key}
  end

  def set_conn_actor(conn, actor) do
    ash_private =
      conn.private
      |> Map.get(:ash, %{})
      |> Map.put(:actor, actor)

    conn
    |> Conn.put_private(:ash, ash_private)
  end

  def assign_current_user(%Phoenix.Socket{} = socket, %User{} = _actor), do: socket

  def assign_current_user(%Phoenix.Socket{} = socket, _actor) do
    socket
    |> Phoenix.Socket.assign(:current_user, nil)
  end

  def assign_current_user(socket, %User{} = _actor), do: socket

  def set_socket_actor(%Phoenix.Socket{} = socket, actor) do
    ash_private =
      socket.private
      |> Map.get(:ash, %{})
      |> Map.put(:actor, actor)

    socket
    |> Phoenix.Socket.assign(:private, %{ash: ash_private})
  end

  def set_ets_user_preferences(turple) when is_tuple(turple) do
    if :ets.whereis(@ets_user_preferences) !== :undefined do
      :ets.insert(@ets_user_preferences, turple)
    else
      :ets.new(@ets_user_preferences, [:set, :public, :named_table])
      :ets.insert(@ets_user_preferences, turple)
    end
  end

  def set_ets_query(turple) when is_tuple(turple) do
    if :ets.whereis(@ets_query_preferences) !== :undefined do
      :ets.insert(@ets_query_preferences, turple)
    else
      :ets.new(@ets_query_preferences, [:set, :public, :named_table])
      :ets.insert(@ets_query_preferences, turple)
    end
  end

  def set_ets_query(_), do: :ok

  def lookup_ets_query(key) when is_atom(key) do
    try do
      [{_key, value}] = :ets.lookup(@ets_query_preferences, key)

      case value do
        nil -> nil
        [] -> nil
        value -> value
      end
    rescue
      _ -> nil
    end
  end

  def lookup_ets_query(_), do: nil

  def set_language_ets(language)
      when not is_nil(language) do
    Gettext.put_locale(Util.to_string!(language))
    Sms.set_ets_user_preferences({:language, Util.to_atom!(language)})
  end

  def set_tz_ets(tz)
      when not is_nil(tz) do
    Sms.set_ets_user_preferences({:tz, tz})
  end

  def calculate_rank(ref, target_number) do
    sorted_ref =
      Enum.sort(ref, :desc)
      |> Enum.reject(&is_nil(&1))

    calculate_rank(sorted_ref, target_number, 1)
  end

  defp calculate_rank([], _target_score, _rank), do: nil

  defp calculate_rank([head | _tail], target_number, rank) when head == target_number do
    rank
  end

  defp calculate_rank([_head | tail], target_number, rank) do
    calculate_rank(tail, target_number, rank + 1)
  end

  def bulk_create_upsert(resource, inputs, actor, opts \\ []) do
    create_action = Keyword.get(opts, :create, :create)
    update_action = Keyword.get(opts, :update, :update)
    destroy_action = Keyword.get(opts, :destroy, :destroy)
    removable = Keyword.get(opts, :removable, false)
    # Start a transaction
    transaction =
      Ash.DataLayer.transaction(resource, fn ->
        # Get existing records
        existing_records = fetch_existing_records(resource, inputs, actor)
        existing_record_ids = Enum.map(existing_records, &ci_string_value(&1.id))

        # Split inputs into records to create and records to update
        {create_records, update_records} = split_records(inputs, existing_record_ids)
        # Create new records
        skip_unknown_inputs =
          create_records
          |> List.first()
          |> param_keys()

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
          update_existing_records(update_records, existing_records, update_action, actor)

        update_results =
          update_results
          |> Enum.map(fn
            {record, _notification} -> record
            _ -> nil
          end)
          |> Enum.reject(&is_nil/1)

        (create_results || []) ++ update_results
      end)

    if removable do
      # Raise if no quey supply
      query =
        Keyword.get(opts, :query)
        |> case do
          nil ->
            raise """
            Missing query option for removable records
            """

          query ->
            query
        end

      Ash.DataLayer.transaction(resource, fn ->
        # Get existing records
        existing_records = fetch_based_records(query, actor)

        # Get missing records
        input_ids = Enum.map(inputs, &get_id/1)
        missing_records = Enum.reject(existing_records, &(ci_string_value(&1.id) in input_ids))

        delete_missing_records(missing_records, destroy_action, actor)
      end)
    end

    transaction
  end

  defp get_id(%{id: id}), do: id
  defp get_id(%{"id" => id}), do: id
  defp get_id(_), do: nil

  defp fetch_based_records(query, actor) do
    Ash.read!(query, actor: actor)
  end

  defp fetch_existing_records(resource, inputs, actor) do
    ids = Enum.map(inputs, &get_id/1)

    resource
    |> Ash.Query.filter(id in ^ids)
    |> Ash.read!(actor: actor)
  end

  defp split_records(inputs, existing_record_ids) do
    Enum.split_with(inputs, fn input -> get_id(input) not in existing_record_ids end)
  end

  defp update_existing_records(records, existing_records, action, actor) do
    Enum.map(records, fn record ->
      existing_record = Enum.find(existing_records, &(ci_string_value(&1.id) == get_id(record)))

      skip_unknown_inputs =
        record
        |> param_keys()

      existing_record
      |> Ash.Changeset.for_update(
        action,
        record,
        actor: actor,
        skip_unknown_inputs: skip_unknown_inputs
      )
      |> Ash.update!(return_notifications?: true)
    end)
  end

  defp delete_missing_records(missing_records, action, actor) do
    Enum.map(missing_records, fn record ->
      record
      |> Ash.Changeset.for_destroy(action)
      |> Ash.destroy!(return_notifications?: true, actor: actor)
    end)
  end

  def ci_string_value(%Ash.CiString{string: string}), do: string
  def ci_string_value(string), do: string

  def get_gender(gender) when is_atom(gender) do
    gender
    |> case do
      :male -> %{en: "Male", km: "ប្រុស"}
      :female -> %{en: "Female", km: "ស្រី"}
      _ -> %{en: "Unknown", km: "មិនស្គាល់"}
    end
  end

  def trunc_fixed(number, precision) when precision in [1, 2, 3] do
    case precision do
      1 -> number |> Kernel.*(10) |> trunc() |> Kernel./(10)
      2 -> number |> Kernel.*(100) |> trunc() |> Kernel./(100)
      3 -> number |> Kernel.*(1000) |> trunc() |> Kernel./(1000)
    end
  end

  def trunc_fixed(number, _precision), do: number

  def json_to_map() do
    json_string = """
    {
    "deletedAt": 0,
    "gradeScoreTemplateDetails": [
        {
            "deletedAt": 0,
            "gradeScoreTemplateId": "bcce74bf-1569-4c5a-8f7a-e0e34b500c19",
            "id": "e1eafe74-e1f4-4587-8115-a1bebde44b0d",
            "insertedAt": "2024-03-19T01:48:44.355667Z",
            "monthsOfYearId": "0635D3E4-DD35-47F7-BB40-6D9BAA19EA8D",
            "sortOrder": 0,
            "type": "MONTHLY",
            "updatedAt": "2024-03-19T01:48:44.355667Z"
        },
        {
            "deletedAt": 0,
            "gradeScoreTemplateId": "bcce74bf-1569-4c5a-8f7a-e0e34b500c19",
            "id": "aee50944-4350-493b-9837-5130ae3e654e",
            "insertedAt": "2024-03-19T01:48:44.356787Z",
            "monthsOfYearId": "62F1D8C6-7EAC-4F3A-B29D-D85A960FA05E",
            "sortOrder": 2,
            "type": "MONTHLY",
            "updatedAt": "2024-03-19T01:48:44.356787Z"
        },
        {
            "deletedAt": 0,
            "gradeScoreTemplateId": "bcce74bf-1569-4c5a-8f7a-e0e34b500c19",
            "id": "48367148-96a4-4887-9b6a-7c0a8a96ade0",
            "insertedAt": "2024-03-19T01:48:44.357525Z",
            "monthsOfYearId": "months_of_year_master_id_1",
            "sortOrder": 3,
            "type": "MONTHLY",
            "updatedAt": "2024-03-19T01:48:44.357525Z"
        },
        {
            "deletedAt": 0,
            "gradeScoreTemplateId": "bcce74bf-1569-4c5a-8f7a-e0e34b500c19",
            "id": "22440d59-e694-4037-b2bb-b8a33876c9d7",
            "insertedAt": "2024-03-19T01:48:44.358274Z",
            "monthsOfYearId": "91256495-80EA-499C-8B76-9ED1836BCC92",
            "sortOrder": 4,
            "type": "SEMESTER",
            "updatedAt": "2024-03-19T01:48:44.358274Z"
        }
    ],
    "id": "bcce74bf-1569-4c5a-8f7a-e0e34b500c19",
    "insertedAt": "2024-03-19T01:48:44.353565Z",
    "name": "ប្រចាំឆមាសទី​ ១",
    "nameEn": "Semester I",
    "note": "ថ្នាក់ទី ៥",
    "subjectGrouping": {
        "deletedAt": 0,
        "gpa": 10,
        "gpaConditionId": "6A8D8EE4-9CB7-4B87-AFE1-027B38C8C436",
        "id": "9543479E-57B9-45E2-B24C-AD62AA3F4EA6",
        "insertedAt": "2023-10-21T09:09:48.201781Z",
        "note": "ថ្នាក់ទី ៥",
        "studyYearId": "AB32B758-E0E0-4CDD-B9EE-3245E9498874",
        "updatedAt": "2023-10-21T09:09:48.201781Z"
    },
    "subjectGroupingId": "9543479E-57B9-45E2-B24C-AD62AA3F4EA6",
    "updatedAt": "2024-03-19T03:11:18.167280Z"
    }
    """

    Jason.decode!(json_string, keys: &Recase.to_snake/1)
  end

  def first_char(string) do
    first =
      case String.to_charlist(string) do
        [first | _rest] -> first
        _ -> nil
      end

    case first do
      nil -> "Cl"
      first -> List.to_string([first])
    end
  end

  def s3_list_folders(bucket, folder) do
    S3.list_objects(bucket, prefix: folder, delimiter: "/")
    |> ExAws.request!()
    |> Map.get(:body)
    |> Map.get(:common_prefixes)
    |> Enum.map(& &1[:prefix])
  end

  def to_gettext(key) do
    Gettext.gettext(SmsWeb.Gettext, key)
  end

  def table_list(excluded_tables, excluded_resources) do
    tables =
      Application.get_env(:sms, :ash_domains)
      |> Enum.map(&Ash.Domain.Info.resources(&1))
      |> List.flatten()
      |> Enum.reject(&(&1 in excluded_resources))
      |> Enum.map(&AshPostgres.DataLayer.Info.table/1)
      |> Enum.reject(&is_nil/1)

    tables ++ excluded_tables
  end
end
