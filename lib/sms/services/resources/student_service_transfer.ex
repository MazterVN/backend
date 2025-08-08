defmodule ServiceApp.Resources.StudentServiceTransfer do
  use Ash.Resource,
    domain: ServiceApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "student_service_transfers"
    repo Sms.Repo

    references do
      reference :from, on_update: :update
      reference :to, on_update: :update
    end
  end

  graphql do
    type :student_service_transfers

    mutations do
      action :create_student_service_transfer, :create_transfer
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    action :create_transfer, :struct do
      constraints instance_of: __MODULE__
      argument :transfer_date, :utc_datetime, allow_nil?: false
      argument :from_id, :uuid, allow_nil?: false
      argument :service_detail_id, :uuid, allow_nil?: false
      run &__MODULE__.Dsl.Actions.CreateTransfer.run(&1, &2)
    end
  end

  policies do
    policy action_type([:action, :read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :transfer_date, :utc_datetime, public?: true
    timestamps(public?: true)
  end

  relationships do
    belongs_to :from, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end

    belongs_to :to, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end
  end
end
