defmodule StudentApp.Resources.EnrollmentSetting do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "enrollment_settings"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:name, :source_study_year_id, :destination_study_year_id],
      where: expr(is_nil(archived_at))
  end

  archive do
    archive_related([
      :enrollment_setting_sources,
      :enrollment_setting_destinations
    ])
  end

  paper_trail do
    change_tracking_mode(:full_diff)
    store_action_name?(true)

    ignore_attributes([:inserted_at, :updated_at])

    belongs_to_actor(:user, AccountApp.Resources.User,
      public?: true,
      domain: AccountApp.Api,
      attribute_type: :string
    )

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:enrollment_setting_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :enrollment_settings

    queries do
      list :list_enrollment_settings, :list
      get :edit_enrollment_setting, :edit
    end

    mutations do
      create :create_related_enrollment_setting, :create_related
      update :update_related_enrollment_setting, :update_related
    end
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :edit do
      get? true
      get_by :id
    end

    create :create_related do
      argument :enrollment_setting_sources, {:array, :map}
      argument :enrollment_setting_destinations, {:array, :map}
      change manage_relationship(:enrollment_setting_sources, type: :direct_control)
      change manage_relationship(:enrollment_setting_destinations, type: :direct_control)
    end

    update :update_related do
      argument :enrollment_setting_sources, {:array, :map}
      argument :enrollment_setting_destinations, {:array, :map}
      change manage_relationship(:enrollment_setting_sources, type: :direct_control)
      change manage_relationship(:enrollment_setting_destinations, type: :direct_control)
    end

    read :list do
      argument :student_id, :uuid
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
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
    uuid_primary_key :id, writable?: true
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :seat_datetime_start, :utc_datetime, public?: true
    attribute :seat_datetime_end, :utc_datetime, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :source_study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    belongs_to :destination_study_year, GradeApp.Resources.StudyYear do
      allow_nil? false
      public? true
    end

    has_many :enrollment_setting_sources, StudentApp.Resources.EnrollmentSettingSource,
      public?: true

    has_many :enrollment_setting_destinations, StudentApp.Resources.EnrollmentSettingDestination,
      public?: true
  end

  calculations do
    calculate :seat_datetime_start_formatted,
              :string,
              expr(seat_datetime_start),
              public?: true

    calculate :seat_datetime_end_formatted,
              :string,
              expr(seat_datetime_end),
              public?: true
  end
end
