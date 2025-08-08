defmodule SmsWeb.Schema.Scalars.AnyType do
  use Absinthe.Schema.Notation

  scalar :any_type, name: "AnyType" do
    description("A scalar that can be any type (string or boolean)")

    parse(&parse_input/1)
    serialize(&serialize_input/1)
  end

  defp parse_input(%Absinthe.Blueprint.Input.String{value: value}) do
    {:ok, value}
  end

  defp parse_input(%Absinthe.Blueprint.Input.Boolean{value: value}) do
    {:ok, value}
  end

  defp parse_input(%Absinthe.Blueprint.Input.Null{}) do
    {:ok, nil}
  end

  defp parse_input(_) do
    :error
  end

  defp serialize_input(value) when is_binary(value) or is_boolean(value) or is_nil(value) do
    value
  end

  defp serialize_input(_) do
    :error
  end
end
