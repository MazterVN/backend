defmodule MediaApp.Resources.ImagePropertySetting do
  use Ash.Resource,
    domain: MediaApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  require Ash.Query

  alias AshGraphql.Types

  postgres do
    table "image_property_settings"
    repo Sms.Repo
  end

  graphql do
    type :image_property_settings

    queries do
      list :list_image_property_settings, :list
      get :edit_image_property_setting, :edit
    end

    mutations do
      create :create_upsert_image_property_setting, :create_upsert
    end
  end

  code_interface do
    define :create
    define :update
    define :edit, args: [:id]
    define :get, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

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

    read :get do
      get? true
      get_by :id
    end

    create :create_upsert do
      upsert? true
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :use_with, Types.ImagePropertyUseWith, public?: true
    attribute :width, :float, allow_nil?: false, public?: true
    attribute :height, :float, allow_nil?: false, public?: true
    attribute :deleted_at, :integer, default: 0, public?: true
    timestamps(public?: true)
  end

  calculations do
    calculate :width_calc, :string, expr(width <> ""), public?: true
    calculate :height_calc, :string, expr(height <> ""), public?: true
  end
end
