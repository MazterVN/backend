defmodule AccountApp.Resources.Menu.Dsl.Arguments do
  defmodule ActiveMenuPath do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          id: [
            allow_nil?: false,
            type: :uuid
          ],
          op: [
            allow_nil?: false,
            type: AccountApp.Resources.Types.ActiveMenuPathOp
          ],
          path: [
            allow_nil?: false,
            type: :string
          ]
        ]
      ]

    def graphql_type(_), do: :active_menu_path
    def graphql_input_type(_), do: :active_menu_path_input
  end

  defmodule MenuPermission do
    use Ash.Type.NewType,
      subtype_of: :map,
      constraints: [
        fields: [
          id: [
            allow_nil?: false,
            type: :uuid
          ],
          permission_id: [
            allow_nil?: false,
            type: :uuid
          ]
        ]
      ]

    def graphql_type(_), do: :menu_permission
    def graphql_input_type(_), do: :menu_permission_input
  end

  defmodule Menu do
    use Ash.Type.NewType,
      subtype_of: :map,
      lazy_init?: true,
      constraints: [
        fields: [
          id: [
            allow_nil?: false,
            type: :uuid
          ],
          menu_id: [
            type: :uuid
          ],
          position: [
            allow_nil?: false,
            type: :integer
          ],
          gettext_id: [
            allow_nil?: false,
            type: :string
          ],
          path: [
            allow_nil?: false,
            type: :string
          ],
          icon_class: [
            allow_nil?: false,
            type: :string
          ],
          svg: [
            type: :string
          ],
          active_paths: [
            allow_nil?: false,
            type: {:array, ActiveMenuPath}
          ],
          active_paths_key: [
            type: :string
          ],
          permission_key: [
            allow_nil?: false,
            type: :string
          ],
          menus: [
            allow_nil?: false,
            type: {:array, __MODULE__}
          ],
          menu_permissions: [
            allow_nil?: false,
            type: {:array, MenuPermission}
          ]
        ]
      ]

    def graphql_type(_), do: :menu
    def graphql_input_type(_), do: :menu_input
  end
end
