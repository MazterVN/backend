defmodule GradeApp.Resources.GradeType do
  use Ash.Resource,
    domain: GradeApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: []

  postgres do
    table "grade_types"
    repo Sms.Repo
  end

  actions do
    default_accept :*

    defaults [:read]

    read :list do
      pagination do
        offset? true
        countable true
        default_limit 100
      end
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :language, :atom do
      constraints one_of: [:en, :km]
      public? true
    end

    attribute :master_id, :string, public?: true
    attribute :name, :string, public?: true
    attribute :sort_order, :integer, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :grade_types, __MODULE__ do
      source_attribute :master_id
      destination_attribute :master_id
      sort language: :desc
      public? true
    end
  end
end
