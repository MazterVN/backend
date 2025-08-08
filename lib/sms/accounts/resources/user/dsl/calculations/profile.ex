defmodule PermissionCalc do
  use Ash.Resource.Calculation

  def load(_query, _opts, _context) do
    [:permission_resources, :permission_actions]
  end

  def calculate(records, _, _context) do
    Enum.map(records, fn record ->
      resources = record.permission_resources
      actions = record.permission_actions

      Enum.zip(resources, actions)
      |> Enum.map(fn {resource, action} ->
        %{
          resource: resource,
          action: action
        }
      end)
    end)
  end
end
