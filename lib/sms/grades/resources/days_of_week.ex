defmodule GradeApp.Resources.DaysOfWeek do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  require Ash.Query

  alias AshGraphql.Types

  postgres do
    table "days_of_weeks"
    repo Sms.Repo

    references do
      reference :days_of_week, on_update: :update
    end
  end

  identities do
    # When not is_nill(days_of_week_id) -> true | false
    identity :unique, [:language, :name, :days_of_week_id]
  end

  graphql do
    type :days_of_weeks

    queries do
      list :list_days_of_weeks, :list
      list :read_days_of_weeks, :general_read
      get :edit_days_of_week, :edit
    end

    mutations do
      create :create_related_days_of_week, :create_related
      update :update_related_days_of_week, :update_related
    end
  end

  code_interface do
    define :create_related
    define :update_related
    define :edit, args: [:id]
    define :read
    define :read_by_language, action: :read_by_language
    define :get, args: [:id]
    define :list_root, action: :list_root
  end

  actions do
    default_accept :*

    defaults [:read, :update, :create, :destroy]

    read :read_by_language do
      argument :language, Types.Language
      prepare build(sort: [sort_order: :asc])
      prepare Helper.Datamanager
    end

    read :list do
      argument :language, Types.Language
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [sort_order: :asc])
      filter expr(is_nil(days_of_week_id))
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end

    read :list_root do
      prepare build(sort: [sort_order: :asc])
      filter expr(is_nil(days_of_week_id))
    end

    read :edit do
      prepare build(load: [:days_of_weeks])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:days_of_weeks])
      get? true
      get_by :id
    end

    update :update_related do
      argument :days_of_weeks, {:array, :map}, allow_nil?: false
      change manage_relationship(:days_of_weeks, type: :direct_control)
    end

    create :create_related do
      argument :days_of_weeks, {:array, :map}, allow_nil?: false
      change manage_relationship(:days_of_weeks, type: :direct_control)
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
    belongs_to :days_of_week, __MODULE__ do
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

    has_many :days_of_weeks, __MODULE__ do
      sort language: :desc
      public? true
    end
  end

  calculations do
    calculate :language_value, :string, expr(i18n_language.localized.name), public?: true
    calculate :value, :string, expr(localized.name), public?: true
  end
end
