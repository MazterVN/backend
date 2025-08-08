defmodule Mix.Tasks.Sms.Gen.PermissionResourceEnum.Docs do
  @moduledoc false

  def short_doc do
    "Generate a permission resource enum"
  end

  def example do
    "mix sms.gen.permission_resource_enum"
  end

  def long_doc do
    """
    #{short_doc()}

    ## Example

    ```bash
    #{example()}
    ```
    """
  end
end

if Code.ensure_loaded?(Igniter) do
  defmodule Mix.Tasks.Sms.Gen.PermissionResourceEnum do
    @shortdoc "#{__MODULE__.Docs.short_doc()}"

    @moduledoc __MODULE__.Docs.long_doc()

    use Igniter.Mix.Task

    @impl Igniter.Mix.Task
    def info(_argv, _composing_task) do
      %Igniter.Mix.Task.Info{
        # Groups allow for overlapping arguments for tasks by the same author
        # See the generators guide for more.
        group: :sms,
        # *other* dependencies to add
        # i.e `{:foo, "~> 2.0"}`
        adds_deps: [],
        # *other* dependencies to add and call their associated installers, if they exist
        # i.e `{:foo, "~> 2.0"}`
        installs: [],
        # An example invocation
        example: __MODULE__.Docs.example(),
        # a list of positional arguments, i.e `[:file]`
        positional: [],
        # Other tasks your task composes using `Igniter.compose_task`, passing in the CLI argv
        # This ensures your option schema includes options from nested tasks
        composes: [],
        # `OptionParser` schema
        schema: [
          # short_name: :string
        ],
        # CLI aliases
        aliases: [
          # s: :short_name
        ],
        # Default values for the options in the `schema`
        defaults: [],
        # A list of options in the schema that are required
        required: []
      }
    end

    @impl Igniter.Mix.Task
    def igniter(igniter) do
      module_name =
        Igniter.Project.Module.parse("AccountApp.Resources.Permission.Dsl.Attributes.Resource")

      polymorphic_resources =
        [
          "permissions",
          "trackers",
          "trackers_versions",
          "languages",
          "languages_versions",
          "tokens",
          "enrollment_payment_attachments",
          "blog_thumbnail_attachments",
          "blog_attachment_attachments",
          "student_note_attachments",
          "student_attendance_attachments",
          "localized_types",
          "student_contacts"
        ]

      table_as_enum_values =
        Application.get_env(:sms, :ash_domains)
        |> Enum.flat_map(&Ash.Domain.Info.resources/1)
        |> Enum.reject(&is_nil(AshPostgres.DataLayer.Info.table(&1)))
        |> Enum.map(&AshPostgres.DataLayer.Info.table/1)
        |> Enum.uniq()
        |> Enum.sort()
        |> Kernel.++(polymorphic_resources)
        |> Enum.map(&":#{&1}")
        |> Enum.join(", ")
        |> then(&"[#{&1}]")

      content = """
          use Ash.Type.Enum,
            values: #{table_as_enum_values}
          def graphql_type(_), do: :permission_resource
          def graphql_input_type(_), do: :permission_resource_input
      """

      igniter
      |> Igniter.Project.Module.find_and_update_or_create_module(
        module_name,
        content,
        fn zipper ->
          {:ok, Igniter.Code.Common.replace_code(zipper, content)}
        end,
        path: "lib/sms/accounts/resources/permission_dsl/attributes/resource.ex"
      )
    end
  end
else
  defmodule Mix.Tasks.Sms.Gen.PermissionResourceEnum do
    @shortdoc "#{__MODULE__.Docs.short_doc()} | Install `igniter` to use"

    @moduledoc __MODULE__.Docs.long_doc()

    use Mix.Task

    def run(_argv) do
      Mix.shell().error("""
      The task 'sms.gen.permission_resource_enum' requires igniter. Please install igniter and try again.

      For more information, see: https://hexdocs.pm/igniter/readme.html#installation
      """)

      exit({:shutdown, 1})
    end
  end
end
