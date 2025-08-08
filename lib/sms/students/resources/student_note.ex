defmodule StudentApp.Resources.StudentNote do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [
      AshGraphql.Resource,
      AshArchival.Resource,
      AshPaperTrail.Resource
    ]

  postgres do
    table "student_notes"
    repo Sms.Repo
    identity_wheres_to_sql unique: "archived_at IS NULL"
  end

  identities do
    identity :unique, [:note_at, :title], where: expr(is_nil(archived_at))
  end

  graphql do
    type :student_notes

    queries do
      list :list_student_notes, :list
      get :edit_student_note, :edit
    end

    mutations do
      create :create_related_student_note, :create_related
      update :update_related_student_note, :update_related
    end
  end

  archive do
    archive_related([
      :student_note_student_services,
      :student_note_student_parents,
      :student_note_employees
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

    mixin({__MODULE__.PaperTrailMixin, :mixin, [:student_note_versions]})

    version_extensions(extensions: [AshGraphql.Resource])
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :edit do
      prepare build(
                load: [
                  :attachments,
                  :student_note_student_services,
                  :student_note_student_parents,
                  :student_note_employees
                ]
              )

      get? true
      get_by :id
    end

    create :create_related do
      argument :attachments, {:array, :map}
      argument :student_note_student_services, {:array, :map}
      argument :student_note_student_parents, {:array, :map}
      argument :student_note_employees, {:array, :map}
      change manage_relationship(:student_note_student_services, type: :direct_control)
      change manage_relationship(:student_note_student_parents, type: :direct_control)
      change manage_relationship(:student_note_employees, type: :direct_control)
      change manage_relationship(:attachments, type: :direct_control)
    end

    update :update_related do
      argument :attachments, {:array, :map}
      argument :student_note_student_services, {:array, :map}
      argument :student_note_student_parents, {:array, :map}
      argument :student_note_employees, {:array, :map}
      change manage_relationship(:student_note_student_services, type: :direct_control)
      change manage_relationship(:student_note_student_parents, type: :direct_control)
      change manage_relationship(:student_note_employees, type: :direct_control)
      change manage_relationship(:attachments, type: :direct_control)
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
    attribute :title, :string, allow_nil?: false, public?: true
    attribute :note, :string, allow_nil?: false, public?: true
    attribute :note_at, :utc_datetime, allow_nil?: false, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :attachments, MediaApp.Resources.Attachment,
      relationship_context: %{data_layer: %{table: "student_note_attachments"}},
      destination_attribute: :resource_id,
      sort: [id: :asc],
      public?: true

    has_many :student_note_student_services, StudentApp.Resources.StudentNoteStudentService,
      public?: true

    has_many :student_note_student_parents, StudentApp.Resources.StudentNoteStudentParent,
      public?: true

    has_many :student_note_employees, StudentApp.Resources.StudentNoteEmployee, public?: true
  end
end
