defmodule ContactApp.Resources.Contact do
  use Ash.Resource,
    domain: ContactApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ]

  postgres do
    polymorphic? true
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :resource_id,
               :type,
               :value
             ],
             where: expr(is_nil(archived_at))
  end

  graphql do
    type :contact

    queries do
      list :list_student_contacts, :list_for_student_contact
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list_for_student_contact do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare set_context(%{data_layer: %{table: "student_contacts"}})
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, public?: true, writable?: true
    attribute :resource_id, :uuid, public?: true

    attribute :type, __MODULE__.Dsl.Attributes.Type do
      allow_nil? false
      public? true
    end

    attribute :value, :string do
      allow_nil? false
      public? true
    end

    timestamps(public?: true)
  end
end
