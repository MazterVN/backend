defmodule StudentApp.Resources.EnrollmentStudentDraft do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias Sms.Resources.Dsl.Attributes.Gender, as: GenderType

  postgres do
    table "enrollment_student_drafts"
    repo Sms.Repo
  end

  graphql do
    type :enrollment_student_drafts

    queries do
      list :list_enrollment_student_drafts, :list
    end
  end

  actions do
    default_accept :*

    defaults [:create, :update, :destroy]

    read :read do
      primary? true
    end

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
    uuid_primary_key :id, writable?: true
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :latin, :string, allow_nil?: false, public?: true
    attribute :dob, :date, allow_nil?: false, public?: true
    attribute :gender, GenderType, allow_nil?: false, public?: true
    attribute :tel, :string, allow_nil?: false, public?: true
    attribute :email, :string, public?: true
    attribute :facebook, :string, public?: true
    attribute :line_id, :string, public?: true

    for field <- [:name, :latin, :dob, :gender, :tel, :email, :facebook, :line_id] do
      attribute :"#{field}_editable", :boolean, default: true, public?: true
    end

    timestamps(public?: true)
  end

  relationships do
    belongs_to :enrollment, StudentApp.Resources.Enrollment do
      allow_nil? false
      public? true
    end

    has_one :i18n_gender, SmsApp.Resources.LocalizedType do
      source_attribute :gender
      destination_attribute :value
      filter namespace: :gender_type
      public? true
    end
  end

  calculations do
    calculate :gender_name_localized, :string do
      calculation expr(i18n_gender.name_localized)
      public? true
    end
  end
end
