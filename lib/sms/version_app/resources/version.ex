defmodule VersionApp.Resources.Version do
  use Ash.Resource,
    domain: VersionApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshOban,
      AshGraphql.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias Sms.Resources.Dsl.Arguments.Datamanager.Type, as: DatamanagerType

  postgres do
    table "versions"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  oban do
    triggers do
      trigger :trigger_release do
        action :trigger_release
        queue :default
        where expr(is_nil(released) and not draft)
        max_attempts 10
        worker_module_name VersionApp.Resources.Version.AshOban.Worker.TriggerRelease
        scheduler_module_name VersionApp.Resources.Version.AshOban.Scheduler.TriggerRelease
      end
    end
  end

  identities do
    identity :unique,
             [
               :platform,
               :app_name,
               :version
             ],
             where: expr(is_nil(archived_at))
  end

  graphql do
    type :version

    queries do
      list :list_versions, :list
      get :edit_version, :edit
    end

    mutations do
      create :create_upsert_version, :create_upsert
    end
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, DatamanagerType
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      get? true
      get_by :id
    end

    create :create_upsert do
      upsert? true
      upsert_identity :unique
    end

    update :trigger_release do
      change __MODULE__.Dsl.Actions.TriggerRelease.Changes.Index
    end
  end

  policies do
    bypass AshOban.Checks.AshObanInteraction do
      authorize_if always()
    end

    policy action_type([:create, :read, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true

    attribute :draft, :boolean do
      default true
      allow_nil? false
      public? true
    end

    attribute :platform, __MODULE__.Dsl.Attributes.Platform do
      allow_nil? false
      public? true
    end

    attribute :app_name, :string do
      allow_nil? false
      public? true
    end

    attribute :version, :string do
      allow_nil? false
      public? true
    end

    attribute :released, :date do
      public? true
    end

    attribute :changes, :string do
      public? true
    end

    timestamps(public?: true)
  end

  relationships do
    has_one :i18n_platform, SmsApp.Resources.LocalizedType do
      source_attribute :platform
      destination_attribute :value
      filter namespace: :platform_type
      public? true
    end
  end

  calculations do
    calculate :localized_platform, :string do
      calculation expr(i18n_platform.name_localized)
      public? true
    end
  end
end
