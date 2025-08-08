defmodule Sms.Util do
  @moduledoc """
  Main utility module that provides access to all utility functions.
  This module delegates to specific utility modules for better organization.
  """
  # Report
  defdelegate extension(format), to: Sms.Util.Report
  defdelegate content_type(format), to: Sms.Util.Report

  # Resource
  defdelegate to_ash_type(type_name_or_resource, opts \\ []), to: Sms.Util.Resource
  defdelegate resource_to_validation(resource), to: Sms.Util.Resource
  defdelegate resource_to_attributes(resource, writable? \\ true), to: Sms.Util.Resource
  # Core
  defdelegate bulk_create_upsert(resource, inputs, actor, opts \\ []), to: Sms.Util.Core
  defdelegate build_validation_map(data), to: Sms.Util.Core

  # Context
  defdelegate context_actor(context), to: Sms.Util.Context
  defdelegate put_metadata(data, key, term), to: Sms.Util.Context
  defdelegate get_actor(socket), to: Sms.Util.Context

  # Socket
  defdelegate set_plug_context(conn, context), to: Sms.Util.Socket
  defdelegate assign_socket_context(socket, map), to: Sms.Util.Socket
  defdelegate get_socket_language(socket), to: Sms.Util.Socket
  defdelegate get_socket_tz(socket), to: Sms.Util.Socket
  defdelegate spark_opts_to_options(self, take), to: Sms.Util.Socket

  # Broadcasting
  defdelegate topic_broadcast!(socket, topic, event, payload), to: Sms.Util.Broadcast
  defdelegate endpoint_broadcast!(topic, event, payload), to: Sms.Util.Broadcast
  defdelegate topic_push!(socket, topic, event, payload), to: Sms.Util.Broadcast

  # Data conversion
  defdelegate to_float!(data), to: Sms.Util.Converter
  defdelegate to_integer!(data), to: Sms.Util.Converter
  defdelegate to_atom!(data), to: Sms.Util.Converter
  defdelegate to_string!(data), to: Sms.Util.Converter

  # String manipulation
  defdelegate to_snake(data), to: Sms.Util.String
  defdelegate to_camel(data), to: Sms.Util.String
  defdelegate to_camel_case!(key), to: Sms.Util.String
  defdelegate to_snake_case!(key), to: Sms.Util.String
  defdelegate to_upcase(data), to: Sms.Util.String
  defdelegate to_downcase(data), to: Sms.Util.String
  defdelegate to_capitalize(data), to: Sms.Util.String

  # DateTime
  defdelegate to_iso8601_list(dates_times), to: Sms.Util.DateTime
  defdelegate localize_datetime_format(date, pattern, locale), to: Sms.Util.DateTime
  defdelegate collect_dates(current, stop, acc, is_running), to: Sms.Util.DateTime

  # Form
  def param_keys(input) when is_map(input), do: Map.keys(input)
  def param_keys(_), do: []

  # Encoding
  defdelegate codable(data, case_type \\ :camel), to: Sms.Util.Encoder
  defdelegate inspect_codable(data), to: Sms.Util.Encoder
  defdelegate to_attachment(bucket, key, namespace), to: Sms.Util.Encoder
end
