defmodule Sms.Util.Resource.Impl do
  alias Sms.Util
  @rangelength_msg "Please enter a value between %{min} and %{max} characters"
  @range_msg "Please enter a value between %{min} and %{max}"
  @min_msg "Please enter a value greater than or equal to %{min}"
  @max_msg "Please enter a value less than or equal to %{max}"
  @minlength_msg "Please enter at least %{min} characters"
  @maxlength_msg "Please enter at most %{max} characters"
  @required_msg "This field is required"

  def resource_to_validation(resource) do
    Ash.Resource.Info.attributes(resource)
    |> Enum.map(&Map.take(&1, [:name, :type, :allow_nil?, :constraints]))
    |> generate_validation()
  end

  def generate_validation(fields) do
    Enum.map(fields, &generate_field_validation/1)
  end

  defp generate_field_validation(field) do
    name =
      field[:name]
      |> to_camel_field()

    %{
      "type" => type(field[:type]),
      "name" => name,
      "validation" => generate_validation_params(field[:allow_nil?], field[:constraints])
    }
  end

  defp generate_validation_params(true, constraints),
    do: constraints_params(list_to_map(constraints))

  defp generate_validation_params(false, constraints) do
    %{
      "required" => [true, @required_msg]
    }
    |> Map.merge(constraints_params(list_to_map(constraints)))
  end

  defp type(Ash.Type.CiString), do: "text"
  defp type(Ash.Type.String), do: "text"
  defp type(Ash.Type.Date), do: "date"
  defp type(Ash.Type.DateTime), do: "datetime-local"
  defp type(Ash.Type.UtcDatetime), do: "datetime-local"
  defp type(Ash.Type.UtcDatetimeUsec), do: "datetime-local"
  defp type(Ash.Type.Integer), do: "number"
  defp type(Ash.Type.Float), do: "number"
  defp type(Ash.Type.Decimal), do: "number"
  defp type(_), do: "text"

  defp constraints_params(%{min: min, max: max}), do: range_params(min, max)
  defp constraints_params(%{min: min}), do: params(min, nil)
  defp constraints_params(%{max: max}), do: params(nil, max)

  defp constraints_params(%{min_length: min, max_length: max}),
    do: rangelength_params(min, max)

  defp constraints_params(%{min_length: min}), do: length_params(min, nil)
  defp constraints_params(%{max_length: max}), do: length_params(nil, max)
  defp constraints_params(_), do: %{}

  defp range_params(min, max) do
    %{
      "range" => [
        length_range(min, max),
        String.replace(@range_msg, "%{min}", to_string(min))
        |> String.replace("%{max}", to_string(max))
      ]
    }
  end

  defp params(nil, nil), do: %{}

  defp params(min, nil) do
    %{
      "min" => [length_range(min, nil), String.replace(@min_msg, "%{min}", to_string(min))]
    }
  end

  defp params(nil, max) do
    %{
      "max" => [length_range(nil, max), String.replace(@max_msg, "%{max}", to_string(max))]
    }
  end

  defp rangelength_params(min, max) do
    %{
      "rangeLength" => [
        length_range(min, max),
        String.replace(@rangelength_msg, "%{min}", to_string(min))
        |> String.replace("%{max}", to_string(max))
      ]
    }
  end

  defp length_params(nil, nil), do: %{}

  defp length_params(min, nil) do
    %{
      "minLength" => [
        length_range(min, nil),
        String.replace(@minlength_msg, "%{min}", to_string(min))
      ]
    }
  end

  defp length_params(nil, max) do
    %{
      "maxLength" => [
        length_range(nil, max),
        String.replace(@maxlength_msg, "%{max}", to_string(max))
      ]
    }
  end

  defp length_range(nil, nil), do: []
  defp length_range(min, nil), do: min
  defp length_range(nil, max), do: max
  defp length_range(min, max), do: [min, max]

  defp to_camel_field(field) when is_atom(field) do
    field
    |> Atom.to_string()
    |> Recase.to_camel()
  end

  defp to_camel_field(field) when is_bitstring(field), do: Recase.to_camel(field)
  defp to_camel_field(field), do: field
  defp list_to_map(list) when is_list(list), do: Enum.into(list, %{})
  defp list_to_map(_), do: %{}

  @type opts :: [prefix: atom(), fields: keyword()]
  @spec to_ash_type(Ash.Resource.t() | atom(), opts()) :: module()
  def to_ash_type(type_name_or_resource, opts \\ []) do
    case Ash.Resource.Info.resource?(type_name_or_resource) do
      true ->
        to_ash_type(type_name_or_resource, true, opts)

      false ->
        to_ash_type(type_name_or_resource, false, opts)
    end
  end

  @type resource? :: boolean()
  @spec to_ash_type(Ash.Resource.t(), resource?(), opts()) :: module()
  defp to_ash_type(resource, true, opts) do
    prefix = Keyword.get(opts, :prefix, :registered)

    gql_type =
      AshGraphql.Resource.Info.type(resource)
      |> then(&"#{prefix}_#{&1}")

    module_name =
      Module.concat([SmsApp.Resources.RegisterGraphQL.Dsl.Types, Recase.to_pascal(gql_type)])

    unless Code.ensure_loaded?(module_name) do
      constraints =
        resource
        |> Ash.Resource.Info.attributes()
        |> Enum.reject(&match?(%Ash.Resource.Attribute{writable?: false}, &1))
        |> Enum.map(&{&1.name, [type: &1.type, allow_nil?: &1.allow_nil?]})
        |> then(&[fields: &1])

      type_name = String.to_atom(gql_type)
      input_type_name = String.to_atom("#{gql_type}_input")

      Module.create(
        module_name,
        quote do
          use Ash.Type.NewType,
            subtype_of: :map,
            constraints: unquote(constraints)

          def graphql_type(_), do: unquote(type_name)
          def graphql_input_type(_), do: unquote(input_type_name)
        end,
        Macro.Env.location(__ENV__)
      )
    end

    module_name
  end

  @spec to_ash_type(atom(), resource?(), opts()) :: module()
  defp to_ash_type(type_name, false, opts) do
    fields = Keyword.fetch!(opts, :fields)
    if fields == [] or is_nil(fields), do: raise("fields cannot be empty or nil")

    module_name =
      Module.concat([
        SmsApp.Resources.RegisterGraphQL.Dsl.Types,
        Recase.to_pascal(Util.to_string!(type_name))
      ])

    unless Code.ensure_loaded?(module_name) do
      input_type_name = String.to_atom("#{type_name}_input")

      Module.create(
        module_name,
        quote do
          use Ash.Type.NewType,
            subtype_of: :map,
            constraints: [
              fields: unquote(fields)
            ]

          def graphql_type(_), do: unquote(type_name)
          def graphql_input_type(_), do: unquote(input_type_name)
        end,
        Macro.Env.location(__ENV__)
      )
    end

    module_name
  end

  @spec resource_to_attributes(Ash.Resource.t(), boolean()) :: [atom()]
  def resource_to_attributes(resource, writable? \\ true) do
    resource
    |> Ash.Resource.Info.attributes()
    |> Enum.reject(&(not match?(%{writable?: ^writable?}, &1)))
    |> Enum.map(& &1.name)
  end
end
