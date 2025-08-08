defmodule TimetableApp.Resources.TimetableEmployee.Timetable do
  use Ash.Resource,
    domain: TimetableApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ]

  postgres do
    table "timetable_employee_timetables"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:timetable_employee_id, :timetable_id], where: expr(is_nil(archived_at))
  end

  graphql do
    type :timetable_employee_timetables

    queries do
      list :list_timetable_employee_timetables, :list
    end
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:timetable_employee_timetable_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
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
    uuid_primary_key :id, writable?: true, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :timetable_employee, TimetableApp.Resources.TimetableEmployee do
      allow_nil? false

      public? true
    end

    belongs_to :timetable, TimetableApp.Resources.Timetable do
      allow_nil? false

      public? true
    end
  end
end
