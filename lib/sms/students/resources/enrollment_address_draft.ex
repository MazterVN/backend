defmodule StudentApp.Resources.EnrollmentAddressDraft do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "enrollment_address_drafts"
    repo Sms.Repo
  end

  identities do
    identity :unique, [:enrollment_id, :village_id]
  end

  graphql do
    type :enrollment_address_drafts

    queries do
      list :list_enrollment_address_drafts, :list
    end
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
    uuid_primary_key :id, writable?: true
    attribute :type, AddressApp.Resources.Dsl.Attributes.Type, allow_nil?: false, public?: true

    for field <- [:village_id] do
      attribute :"#{field}_editable", :boolean, default: true, public?: true
    end

    timestamps(public?: true)
  end

  relationships do
    belongs_to :enrollment, StudentApp.Resources.Enrollment do
      allow_nil? false

      public? true
    end

    belongs_to :village, AddressApp.Resources.Village do
      allow_nil? false
      public? true
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :address_type
      public? true
    end
  end

  calculations do
    calculate :type_name_localized, :string do
      calculation expr(i18n_type.name_localized)
      public? true
    end
  end
end
