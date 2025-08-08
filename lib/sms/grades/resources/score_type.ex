defmodule GradeApp.Resources.ScoreType do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "score_types"
    repo Sms.Repo

    references do
      reference :score_type, on_update: :update
    end
  end

  identities do
    # When not is_nill(score_type_id) -> true | false
    identity :unique, [:language, :name, :score_type_id]
  end

  graphql do
    type :score_types

    queries do
      list :list_score_types, :list
      list :read_score_types, :general_read
      get :edit_score_type, :edit
    end

    mutations do
      create :create_related_score_type, :create_related
      update :update_related_score_type, :update_related
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :edit, args: [:id]
    define :get, args: [:id]
  end

  actions do
    default_accept :*
    defaults [:read, :update, :create, :destroy]

    read :read_by_language do
      argument :language, Types.Language
      prepare Helper.Datamanager
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [sort_order: :asc])
      filter expr(is_nil(score_type_id))
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      prepare build(load: [:score_types])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:score_types])
      get? true
      get_by :id
    end

    update :update_related do
      argument :score_types, {:array, :map}, allow_nil?: false
      change manage_relationship(:score_types, type: :direct_control)
    end

    create :create_related do
      argument :score_types, {:array, :map}, allow_nil?: false
      change manage_relationship(:score_types, type: :direct_control)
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
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :sort_order, :integer, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :score_type, __MODULE__ do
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

    has_many :score_types, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
  end
end
