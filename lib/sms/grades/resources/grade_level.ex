defmodule GradeApp.Resources.GradeLevel do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "grade_levels"
    repo Sms.Repo

    references do
      reference :grade_level, on_update: :update
    end
  end

  identities do
    # When not is_nill(grade_level_id) -> true | false
    identity :unique, [:language, :name, :grade_level_id]
  end

  graphql do
    type :grade_levels

    queries do
      list :list_grade_levels, :list
      list :read_grade_levels, :general_read
      get :edit_grade_level, :edit
    end

    mutations do
      create :create_related_grade_level, :create_related
      update :update_related_grade_level, :update_related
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

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      filter expr(is_nil(grade_level_id))
      prepare build(sort: [sort_order: :asc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :edit do
      prepare build(load: [:grade_levels])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:grade_levels])
      get? true
      get_by :id
    end

    update :update_related do
      argument :grade_levels, {:array, :map}, allow_nil?: false
      change manage_relationship(:grade_levels, type: :direct_control)
    end

    create :create_related do
      argument :grade_levels, {:array, :map}, allow_nil?: false
      change manage_relationship(:grade_levels, type: :direct_control)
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
    belongs_to :grade_level, __MODULE__ do
      public? true
    end

    has_one :localized, __MODULE__ do
      filter expr(language == ^context(:language))
      public? true
    end

    has_one :in_km, __MODULE__ do
      filter expr(language == :km)
      public? true
    end

    has_one :in_en, __MODULE__ do
      filter expr(language == :en)
      public? true
    end

    has_one :i18n_language, SmsApp.Resources.LocalizedType do
      source_attribute :language
      destination_attribute :value
      filter namespace: :language_type
      public? true
    end

    has_many :grade_levels, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true

    calculate :name_localized, :string, expr(localized.name), public?: true
    calculate :name_km, :string, expr(in_km.name), public?: true
    calculate :name_en, :string, expr(in_en.name), public?: true
  end
end
