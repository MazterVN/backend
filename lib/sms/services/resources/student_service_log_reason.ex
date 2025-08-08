defmodule ServiceApp.Resources.StudentServiceLogReason do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "student_service_log_reasons"
    repo Sms.Repo
  end

  identities do
    identity :unique, [:student_service_log_id, :drop_reason_id, :register_reason_id]
  end

  graphql do
    type :student_service_log_reasons
  end

  actions do
    default_accept :*
    defaults [:read, :create, :update, :destroy]
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :student_service_log, ServiceApp.Resources.StudentServiceLog do
      public? true
      allow_nil? false
    end

    belongs_to :drop_reason, GradeApp.Resources.DropReason do
      filter expr(is_nil(drop_reason_id))
      public? true
    end

    belongs_to :register_reason, GradeApp.Resources.RegisterReason do
      filter expr(is_nil(register_reason_id))
      public? true
    end
  end

  calculations do
    calculate :name_calc, :string do
      calculation expr(
                    if(student_service_log.type == :register,
                      do: register_reason.value,
                      else: drop_reason.value
                    )
                  )

      public? true
    end
  end
end
