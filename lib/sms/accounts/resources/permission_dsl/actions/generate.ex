defmodule AccountApp.Resources.Permission.Dsl.Actions.Generate do
  use Ash.Reactor
  require Ash.Query
  alias Ash.Query
  alias AccountApp.Resources.Permission
  alias AccountApp.Resources.Menu
  alias ContactApp.Resources.Contact
  alias MediaApp.Resources.Attachment
  use Sms.Util.Ash.ReactorGenericAction

  read :menu_permission_actions, Menu, :list_all do
    load value(:permission_action)
  end

  ash_step :to_menu_resource_actions do
    argument :menu_permission_actions, result(:menu_permission_actions)

    run fn input, _context ->
      results =
        input.menu_permission_actions
        |> Enum.map(& &1.permission_action)
        |> Enum.uniq()
        |> Enum.map(fn action_name ->
          %Permission{
            id: Ash.UUID.generate(),
            resource: :menus,
            action: action_name,
            action_group: "read",
            description: "read #{action_name}",
            doc_page: "https://docs.cloudware.com.kh/sms/permissions/menus/#{action_name}"
          }
        end)

      {:ok, results}
    end
  end

  ash_step :to_resource_tuples do
    run fn _input, _context ->
      domains =
        Application.get_env(:sms, :ash_domains)
        |> Enum.flat_map(&Ash.Domain.Info.resources/1)
        |> Enum.reject(&is_nil(AshPostgres.DataLayer.Info.table(&1)))
        |> Enum.map(&{String.to_atom(AshPostgres.DataLayer.Info.table(&1)), &1})
        |> Kernel.++([
          {:enrollment_payment_attachments, Attachment},
          {:blog_thumbnail_attachments, Attachment},
          {:blog_attachment_attachments, Attachment},
          {:student_contacts, Contact},
          {:student_attendance_attachments, Attachment},
          {:student_note_attachments, Attachment}
        ])

      {:ok, domains}
    end
  end

  ash_step :to_resource_actions do
    argument :resource_tuples, result(:to_resource_tuples)

    run fn input, _context ->
      results =
        input.resource_tuples
        |> Enum.flat_map(fn {resource_table, resource} ->
          resource
          |> Ash.Resource.Info.actions()
          |> Enum.map(fn action ->
            action_name = action.name
            is_read = match?(%Ash.Resource.Actions.Read{}, action)
            action_group = if is_read, do: "read", else: "write"

            %Permission{
              id: Ash.UUID.generate(),
              resource: resource_table,
              action: action_name,
              action_group: action_group,
              description: "#{action_group} #{resource_table}",
              doc_page:
                "https://docs.cloudware.com.kh/sms/permissions/#{resource_table}/#{action_name}"
            }
          end)
        end)

      {:ok, results}
    end
  end

  ash_step :inputs do
    argument :to_resource_actions, result(:to_resource_actions)
    argument :to_menu_resource_actions, result(:to_menu_resource_actions)

    run fn input, _context ->
      results =
        input.to_resource_actions
        |> Kernel.++(input.to_menu_resource_actions)
        |> Enum.map(
          &Map.take(&1, [:id, :resource, :action, :action_group, :description, :doc_page])
        )

      {:ok, results}
    end
  end

  ash_step :unused_permission_query do
    argument :inputs, result(:inputs)

    run fn input, context ->
      predicates =
        input.inputs
        |> Enum.map(fn %{resource: resource, action: action} ->
          [resource: resource, action: action]
        end)

      destroy_query =
        Permission
        |> Query.filter_input(not: [or: predicates])

      {:ok, destroy_query}
    end
  end

  transaction :in_transaction, [Permission] do
    ash_step :remove_unused_permissions do
      argument :unused_permission_query, result(:unused_permission_query)

      run fn input, context ->
        case Ash.bulk_destroy(input.unused_permission_query, :hard_destroy, %{},
               actor: context.actor,
               return_errors?: true
             ) do
          %Ash.BulkResult{
            status: :error,
            errors: errors
          } ->
            {:error, %GeneralError{message: inspect(errors)}}

          result ->
            {:ok, result}
        end
      end
    end

    bulk_create :bulk_create_upsert_permissions, Permission, :create do
      initial(result(:inputs))
      upsert?(true)
      upsert_identity(:unique)
      upsert_fields([:resource, :action])
      return_errors?(true)
    end
  end

  ash_step :finalize do
    wait_for([:in_transaction])

    run fn _, _ ->
      {:ok, true}
    end
  end

  return(:finalize)
end
