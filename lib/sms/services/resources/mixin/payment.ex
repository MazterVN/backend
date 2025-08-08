defmodule ServiceApp.Resources.Payment.PaperTrailMixin do
  require Ash.Query
  require Ash.Expr

  def mixin(type) do
    quote do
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
          list(:list_payment_versions, :list)
        end
      end
    end
  end
end
