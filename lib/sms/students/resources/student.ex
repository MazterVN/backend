defmodule StudentApp.Resources.Student do
  use Ash.Resource,
    domain: StudentApp.Api,
    data_layer: AshPostgres.DataLayer,
    extensions: [
      AshGraphql.Resource
    ],
    authorizers: [Ash.Policy.Authorizer]

  @default_image Application.compile_env(:sms, :statics)[:placeholder_image_s3_uri]

  require Ash.Query
  require Ash.Sort

  require Ash.Resource.Preparation.Builtins
  require Ash.Resource.Preparation.Builtins

  alias StudentApp.Resources.Calculations
  alias Sms.Resources.Dsl.Attributes.Gender, as: GenderType

  # Module attributes
  postgres do
    table "students"
    repo Sms.Repo
  end

  graphql do
    type :students

    queries do
      list :list_students, :list
      get :edit_student, :edit
    end

    mutations do
      create :create_related_student, :create_related
      update :update_related_student, :update_related
    end
  end

  code_interface do
    define :edit, args: [:id]
  end

  actions do
    default_accept :*

    defaults [:read, :create, :update, :destroy]

    read :read_by_student_service_id do
      argument :student_service_id, :uuid, allow_nil?: false
      filter expr(student_service.id == ^arg(:student_service_id))
    end

    create :create_related do
      argument :contacts, {:array, :map}
      argument :student_relatives, {:array, :map}
      argument :student_parents, {:array, :map}
      argument :student_addresses, {:array, :map}
      argument :student_images, {:array, :map}
      change manage_relationship(:student_relatives, type: :direct_control)
      change manage_relationship(:contacts, type: :direct_control)
      change manage_relationship(:student_parents, type: :direct_control)
      change manage_relationship(:student_addresses, type: :direct_control)
      change manage_relationship(:student_images, type: :direct_control)
    end

    update :update_related do
      argument :contacts, {:array, :map}
      argument :student_relatives, {:array, :map}
      argument :student_parents, {:array, :map}
      argument :student_addresses, {:array, :map}
      argument :student_images, {:array, :map}
      change manage_relationship(:student_relatives, type: :direct_control)
      change manage_relationship(:contacts, type: :direct_control)
      change manage_relationship(:student_parents, type: :direct_control)
      change manage_relationship(:student_addresses, type: :direct_control)
      change manage_relationship(:student_images, type: :direct_control)
    end

    read :list do
      argument :datamanager, Sms.Resources.Dsl.Arguments.Datamanager.Type
      prepare build(sort: [inserted_at: :desc])
      prepare Helper.Datamanager

      pagination do
        offset? true
        countable true
        default_limit 200
      end
    end

    read :edit do
      get? true
      get_by :id
      prepare build(load: [:contacts, :student_relatives])
    end
  end

  policies do
    policy action_type([:read, :create, :update, :destroy]) do
      authorize_if Sms.RoleAccess
    end
  end

  attributes do
    uuid_primary_key :id, writable?: true
    attribute :book_id, :string, allow_nil?: false, public?: true, default: "00000"
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :latin, :string, public?: true
    attribute :dob, :date, public?: true
    attribute :gender, GenderType, public?: true
    attribute :tel, :string, public?: true
    attribute :email, :string, public?: true
    attribute :facebook, :string, public?: true
    attribute :line_id, :string, public?: true
    timestamps(public?: true)
  end

  relationships do
    has_many :student_relatives, StudentApp.Resources.StudentRelative do
      public? true
    end

    has_one :i18n_gender, SmsApp.Resources.LocalizedType do
      source_attribute :gender
      destination_attribute :value
      filter namespace: :gender_type
      public? true
    end

    has_many :contacts, ContactApp.Resources.Contact,
      relationship_context: %{data_layer: %{table: "student_contacts"}},
      destination_attribute: :resource_id,
      public?: true

    has_many :invoices, ServiceApp.Resources.Invoice do
      public? true
    end

    has_many :student_addresses, StudentApp.Resources.StudentAddress do
      sort inserted_at: :asc
      public? true
    end

    has_one :pob_address, StudentApp.Resources.StudentAddress do
      filter expr(type == :pob)
      sort [{Ash.Sort.expr_sort(study_year.begins_at), :desc}]
      from_many? true
      public? true
    end

    has_one :current_address, StudentApp.Resources.StudentAddress do
      filter expr(type == :current)
      sort [{Ash.Sort.expr_sort(study_year.begins_at), :desc}]
      from_many? true
      public? true
    end

    has_many :student_images, StudentApp.Resources.StudentImage do
      sort inserted_at: :desc
      public? true
    end

    has_one :student_image, StudentApp.Resources.StudentImage do
      from_many? true
      sort inserted_at: :desc
      public? true
    end

    has_many :student_parents, StudentApp.Resources.StudentParent do
      source_attribute :id
      destination_attribute :student_id
      public? true
    end

    many_to_many :parents, ParentApp.Resources.Parent do
      through StudentApp.Resources.StudentParent
      source_attribute :id
      source_attribute_on_join_resource :student_id
      destination_attribute :id
      destination_attribute_on_join_resource :parent_id
      sort type: :asc
      public? true
    end

    has_one :father, ParentApp.Resources.Parent do
      no_attributes? true
      filter expr(id == parent(parents.id))
      filter expr(type == :father)
      from_many? true
      public? true
    end

    has_one :mother, ParentApp.Resources.Parent do
      no_attributes? true
      filter expr(id == parent(parents.id))
      filter expr(type == :mother)
      from_many? true
      public? true
    end

    many_to_many :files, MediaApp.Resources.File do
      through StudentApp.Resources.StudentImage
      source_attribute :id
      source_attribute_on_join_resource :student_id
      destination_attribute :id
      destination_attribute_on_join_resource :file_id
      join_relationship :student_images
      sort inserted_at: :desc
      public? true
    end

    has_many :student_services, ServiceApp.Resources.StudentService do
      public? true

      filter expr(
               is_nil(type(^context(:is_active), :boolean)) or is_active == ^context(:is_active)
             )
    end

    has_one :student_service, ServiceApp.Resources.StudentService do
      public? true
    end

    has_many :additional_services, ServiceApp.Resources.StudentService do
      filter expr(study_year_id == ^context(:study_year_id))
      filter expr(shift_type == :other)
      sort inserted_at: :asc
      public? true
    end

    has_many :fulltime_services, ServiceApp.Resources.StudentService do
      filter expr(study_year_id == ^context(:study_year_id))
      filter expr(shift_type == :fulltime)
      sort inserted_at: :asc
      public? true
    end
  end

  calculations do
    calculate :gender_value, :string, expr(i18n_gender.name_localized), public?: true
    calculate :gender_km, :string, expr(i18n_gender.name_km), public?: true
    calculate :gender_en, :string, expr(i18n_gender.name_en), public?: true

    calculate :name_calc, :string do
      calculation expr(name <> " / " <> gender_value <> " / " <> tel)
      public? true
    end

    calculate :s3_profile_uri, :string do
      calculation expr(if(is_nil(student_image.uri), do: @default_image, else: student_image.uri))
      public? true
    end

    calculate :s3_path, :string do
      calculation Calculations.ProfileS3Path
      public? true
    end

    calculate :localized_gender, :string do
      calculation expr(i18n_gender.name_localized)
      public? true
    end

    calculate :gender_abbr_km, :string do
      calculation expr(i18n_gender.name_km)
      public? true
    end

    calculate :gender_abbr_en, :string do
      calculation expr(i18n_gender.name_en)
      public? true
    end
  end

  aggregates do
    first :profile_path, :files, :path do
      filterable? false
      public? true
    end

    first :profile_uri, :student_images, :uri do
      filterable? false
      public? true
    end

    first :address_pob, [:student_addresses], :address do
      filter expr(type == :pob)
      sort [{Ash.Sort.expr_sort(study_year.sort_order), :desc}]
      public? true
    end

    first :address_current, [:student_addresses], :address do
      filter expr(type == :current)
      sort [{Ash.Sort.expr_sort(study_year.sort_order), :desc}]
      public? true
    end
  end
end
