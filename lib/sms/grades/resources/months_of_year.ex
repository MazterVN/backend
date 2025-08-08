defmodule GradeApp.Resources.MonthsOfYear do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  alias AshGraphql.Types

  postgres do
    table "months_of_years"
    repo Sms.Repo

    references do
      reference :months_of_year, on_update: :update
    end
  end

  identities do
    # When not is_nill(months_of_year_id) -> true | false
    identity :unique, [:language, :name, :months_of_year_id]
  end

  graphql do
    type :months_of_years

    queries do
      list :list_months_of_years, :list
      list :read_months_of_years, :general_read
      get :edit_months_of_year, :edit
    end

    mutations do
      create :create_related_months_of_year, :create_related
      update :update_related_months_of_year, :update_related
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
      prepare Helper.Datamanager
      filter expr(is_nil(months_of_year_id))
      prepare build(sort: [sort_order: :asc])

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      prepare build(load: [:months_of_years])
      get? true
      get_by :id
    end

    read :get do
      prepare build(load: [:months_of_years])
      get? true
      get_by :id
    end

    update :update_related do
      argument :months_of_years, {:array, :map}, allow_nil?: false
      change manage_relationship(:months_of_years, type: :direct_control)
    end

    create :create_related do
      argument :months_of_years, {:array, :map}, allow_nil?: false
      change manage_relationship(:months_of_years, type: :direct_control)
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
    belongs_to :months_of_year, __MODULE__ do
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

    # Join helper
    has_one :grade_score_template_detail, GradeScoreApp.Resources.GradeScoreTemplateDetail do
      source_attribute :id
      destination_attribute :months_of_year_id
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

    has_many :months_of_years, __MODULE__ do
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
