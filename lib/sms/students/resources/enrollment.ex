defmodule StudentApp.Resources.Enrollment do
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
    table "enrollments"
    repo Sms.Repo

    references do
      reference :student_service, on_update: :update
    end

    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:student_service_id], where: expr(is_nil(archived_at))
  end

  archive do
    archive_related([
      :enrollment_student_drafts,
      :enrollment_address_drafts,
      :enrollment_parent_drafts,
      :enrollment_payment_attachments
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:enrollment_versions]})
    version_extensions(extensions: [AshGraphql.Resource])
  end

  graphql do
    type :enrollments

    mutations do
      create :create_enrollment, :create_related
    end

    queries do
      list :list_enrollments, :list
      read_one :enrollment_form, :form
      get :edit_enrollment, :edit
    end

    mutations do
      create :create_related_enrollment, :create_related
      update :update_related_enrollment, :update_related
    end
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:create, :update, :destroy, :read]

    read :form do
      transaction? true
      argument :enrollment_setting_id, :uuid, allow_nil?: false
      argument :student_id, :uuid, allow_nil?: false
    end

    read :edit do
      get? true
      get_by :id
    end

    create :create_related do
      argument :enrollment_student_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_address_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_parent_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_payment_attachments, {:array, :map}, allow_nil?: false
      change manage_relationship(:enrollment_student_drafts, type: :direct_control)
      change manage_relationship(:enrollment_address_drafts, type: :direct_control)
      change manage_relationship(:enrollment_parent_drafts, type: :direct_control)
      change manage_relationship(:enrollment_payment_attachments, type: :direct_control)
    end

    update :update_related do
      argument :enrollment_student_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_address_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_parent_drafts, {:array, :map}, allow_nil?: false
      argument :enrollment_payment_attachments, {:array, :map}, allow_nil?: false
      change manage_relationship(:enrollment_student_drafts, type: :direct_control)
      change manage_relationship(:enrollment_address_drafts, type: :direct_control)
      change manage_relationship(:enrollment_parent_drafts, type: :direct_control)
      change manage_relationship(:enrollment_payment_attachments, type: :direct_control)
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
    attribute :state, __MODULE__.Dsl.Attributes.State, default: :pending, public?: true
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

    has_many :enrollment_student_drafts, StudentApp.Resources.EnrollmentStudentDraft,
      public?: true

    has_many :enrollment_address_drafts, StudentApp.Resources.EnrollmentAddressDraft,
      public?: true

    has_many :enrollment_parent_drafts, StudentApp.Resources.EnrollmentParentDraft, public?: true

    has_many :enrollment_payment_attachments, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "enrollment_payment_attachments"}},
      destination_attribute: :resource_id,
      public?: true

    belongs_to :student_service, ServiceApp.Resources.StudentService do
      allow_nil? false
      public? true
    end

    belongs_to :enrollment_setting_destination,
               StudentApp.Resources.EnrollmentSettingDestination do
      allow_nil? false

      public? true
    end

    belongs_to :building_room_seat, BuildingApp.Resources.BuildingRoomSeat do
      public? true
    end

    has_one :i18n_state, SmsApp.Resources.LocalizedType do
      source_attribute :state
      destination_attribute :value
      filter namespace: :enrollment_state_type
      public? true
    end
  end

  calculations do
    calculate :created, :boolean, expr(not is_nil(inserted_at)), public?: true

    calculate :state_name_localized, :string do
      calculation expr(i18n_state.name_localized)
      public? true
    end
  end
end
