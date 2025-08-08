defmodule ServiceApp.Resources.StudentService.Dsl.Actions.ExportStudentProfileJob do
  @moduledoc """
  Handles the export of student profiles to a ZIP file and notifies users via Telegram.
  This module is responsible for:
  - Fetching student profile data
  - Creating a ZIP file with student profiles
  - Uploading to S3
  - Sending notification via Telegram
  """

  alias Sms.{GeneratedGraphQL, Util}
  alias Utils.Absinthe

  use Ash.Resource.Actions.Implementation

  @type export_result :: {:ok, String.t()} | {:error, any()}

  # @doc """
  # Executes the student profile export process.

  # ## Parameters
  #   * input - Map containing arguments and context
  #   * _opts - Options (unused)
  #   * context - The context containing actor information

  # ## Returns
  #   * `{:ok, true}` - On successful export
  #   * `{:error, reason}` - On failure
  # """
  def run(input, _opts, context) do
    actor = Util.context_actor(context)

    with {:ok, arguments} <- prepare_arguments(input),
         {:ok, service_name_join} <- fetch_service_names(arguments, actor),
         {:ok, items} <- fetch_student_data(arguments, actor),
         {:ok, client_zip_name} <-
           build_zip_filename(arguments.service_detail_ids, service_name_join, items),
         {:ok, _} <- process_export(items, client_zip_name, actor) do
      {:ok, true}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  # Private Functions
  @spec prepare_arguments(map()) :: {:ok, map()}
  defp prepare_arguments(input) do
    arguments =
      input
      |> Map.get(:arguments, %{})
      |> Map.drop([:context])

    context =
      input
      |> Map.get(:arguments, %{})
      |> Map.get(:context, %{})

    {:ok,
     %{
       arguments: arguments,
       context: context,
       service_detail_ids: Map.get(arguments, :service_detail_ids, [])
     }}
  end

  @spec fetch_service_names(map(), map()) :: {:ok, String.t()}
  defp fetch_service_names(%{arguments: arguments, context: context}, actor) do
    service_names =
      GeneratedGraphQL.list_service_name_by_service_detail_ids()
      |> Absinthe.data(SmsWeb.GraphqlSchema,
        variables: arguments,
        context: context,
        actor: actor
      )
      |> Map.get(:results, [])
      |> Enum.map(& &1.service_name_calc)
      |> Enum.join("-")

    {:ok, service_names}
  end

  @spec fetch_student_data(map(), map()) :: {:ok, list()}
  defp fetch_student_data(%{arguments: arguments, context: context}, actor) do
    items =
      GeneratedGraphQL.export_student_profile_data()
      |> Absinthe.data(SmsWeb.GraphqlSchema,
        variables: arguments,
        context: context,
        actor: actor
      )

    {:ok, items}
  end

  @spec build_zip_filename(list(String.t()), String.t(), list()) :: {:ok, String.t()}
  defp build_zip_filename(service_detail_ids, service_name_join, items) do
    filename = zip_filename(service_detail_ids, service_name_join, length(items))
    {:ok, filename}
  end

  @spec process_export(list(), String.t(), map()) :: export_result
  defp process_export([], _, actor) do
    Sms.Telegram.NotifyBot.send_message(
      actor.telegram_chat_id,
      "This class have no student. Please try another!"
    )

    {:ok, nil}
  end

  defp process_export(items, client_zip_name, actor) do
    download_and_zip(items, client_zip_name)
    |> case do
      {:ok, url} ->
        Sms.Telegram.NotifyBot.send_message(actor.telegram_chat_id, url)
        {:ok, url}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc false
  @spec zip_filename(list(), String.t(), non_neg_integer()) :: String.t()
  defp zip_filename([_], service_name_join, total_items),
    do: service_name_join <> "-(#{total_items} items).zip"

  defp zip_filename(_, _, total_items),
    do: "ការជ្រើសរើសដោយផ្ទាល់ដៃ-(#{total_items} items).zip"

  # @doc """
  # Downloads student profiles and creates a ZIP file.

  # ## Parameters
  #   * items - List of student profile items
  #   * zip_name - Name of the ZIP file

  # ## Returns
  #   * `{:ok, presigned_url}` - S3 presigned URL for the ZIP file
  #   * `{:error, reason}` - On failure
  # """
  defp download_and_zip(items, zip_name) do
    uuid_path = Ash.UUID.generate()
    tmp_dir = Path.join("/tmp/s3_files", uuid_path)
    File.mkdir_p!(tmp_dir)

    with {:ok, _} <- download_files(items, tmp_dir),
         {:ok, presigned_url} <- create_and_upload_zip(tmp_dir, zip_name, uuid_path) do
      remove_tmp_dir(tmp_dir)
      {:ok, presigned_url}
    else
      {:error, reason} ->
        require Logger
        Logger.error("Failed to download and zip files: #{inspect(reason)}")
        remove_tmp_dir(tmp_dir)
        {:error, reason}
    end
  end

  defp download_files(items, tmp_dir) do
    try do
      Enum.each(items, fn item ->
        {bucket, key} = parse_s3_uri(item.student.s3_profile_uri)
        extension = Path.extname(key)
        filename = item.student.name <> extension
        tmp_filepath = Path.join(tmp_dir, filename)

        ExAws.S3.download_file(bucket, key, tmp_filepath)
        |> ExAws.request!()
      end)

      {:ok, nil}
    rescue
      e ->
        {:error, e}
    end
  end

  defp create_and_upload_zip(tmp_dir, zip_name, uuid_path) do
    files =
      File.ls!(tmp_dir)
      |> Enum.map(&{String.to_charlist(&1), File.read!(Path.join(tmp_dir, &1))})

    zip_path =
      Path.join(tmp_dir, zip_name)
      |> String.to_charlist()

    s3_zip_key = Path.join(uuid_path, zip_name)

    with {:ok, _zip_path} <- :zip.create(zip_path, files),
         {:ok, presigned_url} <- upload_and_presigned(s3_zip_key, zip_path) do
      {:ok, presigned_url}
    else
      {:error, reason} ->
        require Logger
        Logger.error("Failed to create or upload ZIP: #{inspect(reason)}")
        {:error, reason}
    end
  end

  defp parse_s3_uri(s3_uri) do
    [_protocol, "", bucket | key_parts] = String.split(s3_uri, "/")
    key = Enum.join(key_parts, "/")
    {bucket, key}
  end

  defp upload_and_presigned(s3_key, zip_path) do
    temp_bucket = Application.fetch_env!(:sms, :temp_bucket)
    zip_content = File.read!(zip_path)

    with {:ok, _} <- ExAws.S3.put_object(temp_bucket, s3_key, zip_content) |> ExAws.request(),
         config <- ExAws.Config.new(:s3),
         {:ok, url} <- ExAws.S3.presigned_url(config, :get, temp_bucket, s3_key) do
      {:ok, url}
    else
      reason ->
        {:error, reason}
    end
  end

  defp remove_tmp_dir(tmp_dir) when is_binary(tmp_dir) do
    if File.exists?(tmp_dir) do
      File.rm_rf(tmp_dir)
    end
  end
end
