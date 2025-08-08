defmodule GradeScoreApp.Resources.SubjectGroupingServiceDetail do
  use Ash.Resource,
    domain: GradeScoreApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource
    ]

  postgres do
    table "subject_grouping_service_details"
    repo Sms.Repo

    references do
      reference :study_year, on_update: :update
      reference :subject_grouping, on_update: :update
      reference :service_detail, on_update: :update
    end
  end

  identities do
    identity :unique, [:study_year_id, :service_detail_id]
  end

  graphql do
    type :subject_grouping_service_details

    queries do
      list :list_subject_grouping_service_details, :list
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare Helper.Datamanager
      prepare build(load: [:sort_order], sort: [:sort_order])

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
  end

  relationships do
    belongs_to :study_year, GradeApp.Resources.StudyYear, allow_nil?: false, public?: true

    belongs_to :subject_grouping, GradeScoreApp.Resources.SubjectGrouping,
      allow_nil?: false,
      public?: true

    belongs_to :service_detail, ServiceApp.Resources.ServiceDetail,
      allow_nil?: false,
      public?: true
  end

  calculations do
    calculate :sort_order, :string, expr(service_detail.service_name.name_localized),
      public?: true

    calculate :service_name_calc, :string, expr(service_detail.service_name.value), public?: true

    calculate :service_name_en_calc, :string, expr(service_detail.service_name_ens.name),
      public?: true

    calculate :service_name_km_calc, :string, expr(service_detail.service_name_kms.name),
      public?: true
  end
end
