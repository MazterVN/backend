defmodule GradeApp.Resources.Relative do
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
    table "relatives"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    # When not is_nill(relative_id) -> true | false
    identity :unique, [:language, :name, :relative_id], where: expr(is_nil(archived_at))
  end

  graphql do
    type :relatives

    queries do
      list :list_relatives, :list
      list :read_relatives, :general_read
      get :edit_relative, :edit
    end

    mutations do
      update :update_related_relative, :update_related
      create :create_related_relative, :create_related
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :edit, args: [:id]
    define :read
    define :get, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :update, :destroy, :create]

    read :read_by_language do
      argument :language, Types.Language
      prepare Helper.Datamanager
      filter expr(not is_nil(master_id))
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [sort_order: :asc])
      prepare Helper.Datamanager
      filter expr(is_nil(relative_id))

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      prepare build(load: [:relatives])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:relatives])
      get? true
      get_by :id
    end

    update :update_related do
      argument :relatives, {:array, :map}, allow_nil?: false
      change manage_relationship(:relatives, type: :direct_control)
    end

    create :create_related do
      argument :relatives, {:array, :map}, allow_nil?: false
      change manage_relationship(:relatives, type: :direct_control)
    end

    read :general_read do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      prepare build(sort: [language: :desc])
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
    attribute :sort_order, :integer, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :relative, __MODULE__ do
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

    has_many :relatives, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
  end
end
