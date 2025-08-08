defmodule ServiceApp.Resources.StudentService.PaperTrailMixin do
  require Ash.Query
  require Ash.Expr

  def mixin(type) do
    quote do
      postgres do
        references do
          reference(:user, on_update: :update)
          reference(:version_source, on_update: :update, on_delete: :delete)
        end
      end

      attributes do
        update_timestamp(:version_at, public?: true)
      end

      actions do
        default_accept(:*)

        read :list do
          argument(:datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type)
          prepare(&Helper.Datamanager.to_query/2)

          pagination do
            offset?(true)
            countable(true)
            default_limit(200)
          end
        end
      end

      graphql do
        type(unquote(type))

        queries do
          list(:list_student_service_versions, :list)
        end
      end
    end
  end
end
