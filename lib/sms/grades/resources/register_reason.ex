defmodule GradeApp.Resources.RegisterReason do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "register_reasons"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    # When not is_nill(register_reason_id) -> true | false
    identity :unique, [:language, :name, :register_reason_id], where: expr(is_nil(archived_at))
  end

  graphql do
    type :register_reasons

    queries do
      list :list_register_reasons, :list
      get :edit_register_reason, :edit
    end

    mutations do
      update :update_related_register_reason, :update_related
      create :create_related_register_reason, :create_related
    end
  end

  actions do
    default_accept :*
    defaults [:read, :update, :destroy, :create]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :asc])
      prepare Helper.Datamanager
      filter expr(is_nil(register_reason_id))

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    create :create_related do
      argument :register_reasons, {:array, :map}, allow_nil?: false
      change manage_relationship(:register_reasons, type: :direct_control)
    end

    update :update_related do
      argument :register_reasons, {:array, :map}, allow_nil?: false
      change manage_relationship(:register_reasons, type: :direct_control)
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :language, Types.Language, allow_nil?: false, public?: true
    attribute :name, :string, public?: true, allow_nil?: false
    timestamps(public?: true)
  end

  relationships do
    belongs_to :register_reason, __MODULE__ do
      public? true
    end

    has_one :localized, __MODULE__ do
      filter expr(language == ^context(:language))
      public? true
    end

    has_one :i18n_language, SmsApp.Resources.LocalizedType do
      source_attribute :language
      destination_attribute :value
      filter namespace: :language_type
      public? true
    end

    has_many :register_reasons, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
  end
end
