defmodule Sms.Util.Resource do
  alias Sms.Util.Resource.Impl

  defdelegate to_ash_type(type_name_or_resource, opts \\ []), to: Impl
  defdelegate resource_to_validation(resource), to: Impl
  defdelegate resource_to_attributes(resource, writable? \\ true), to: Impl
end
