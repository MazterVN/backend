defmodule MediaApp.Resources.Attachment do
  use Ash.Resource,
    domain: MediaApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  alias AshGraphql.Types

  postgres do
    polymorphic? true
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique,
             [
               :resource_id,
               :bucket,
               :key
             ],
             where: expr(is_nil(archived_at))
  end

  graphql do
    type :attachment

    queries do
      list :list_attachments, :list_for_enrollment_payment
      action :uri_to_presigned_url, :uri_to_presigned_url
    end
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :list_for_enrollment_payment do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare set_context(%{data_layer: %{table: "enrollment_payment_attachments"}})
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    action :uri_to_presigned_url, :string do
      argument :uri, :string, allow_nil?: false
      run __MODULE__.Dsl.Actions.UriToPresignedUrl
    end

    read :for_student_note do
      prepare set_context(%{data_layer: %{table: "student_note_attachments"}})
    end
  end

  policies do
    policy action_type(:read) do
      authorize_if always()
    end

    policy action_type([:action, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, public?: true, writable?: true
    attribute :resource_id, :uuid, public?: true
    attribute :bucket, :string, allow_nil?: false, public?: true
    attribute :key, :string, allow_nil?: false, public?: true
    attribute :note, :string, public?: true

    attribute :type, __MODULE__.Dsl.Attributes.Type,
      default: :other,
      public?: true,
      allow_nil?: false

    attribute :namespace, Types.AttachmentNamespace, default: :all, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_one :student_note_student_service, StudentApp.Resources.StudentNoteStudentService do
      source_attribute :resource_id
      destination_attribute :student_note_id
      public? true
    end

    has_one :student_note, StudentApp.Resources.StudentNote do
      source_attribute :resource_id
      destination_attribute :id
      public? true
    end

    has_one :i18n_type, SmsApp.Resources.LocalizedType do
      source_attribute :type
      destination_attribute :value
      filter namespace: :attachment_type
      public? true
    end
  end

  calculations do
    calculate :uri, :string do
      calculation expr("s3://#{bucket}/#{key}")
      public? true
    end

    calculate :cdn, :string do
      calculation MediaApp.Resources.Calculations.CDN
      public? true
    end

    calculate :name, :string do
      calculation expr(fragment("substring(? FROM '[^/]+$')", key))
      public? true
    end

    calculate :type_name_localized, :string, expr(i18n_type.name_localized), public?: true
  end
end
