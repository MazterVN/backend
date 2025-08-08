defmodule StudentApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource StudentApp.Resources.Student
    resource StudentApp.Resources.StudentImage
    resource StudentApp.Resources.StudentParent
    resource StudentApp.Resources.StudentAddress
    resource StudentApp.Resources.StudentNote
    resource StudentApp.Resources.StudentNote.Version
    resource StudentApp.Resources.StudentNoteStudentService
    resource StudentApp.Resources.StudentNoteStudentParent
    resource StudentApp.Resources.StudentNoteEmployee
    resource StudentApp.Resources.EnrollmentSetting
    resource StudentApp.Resources.EnrollmentSetting.Version
    resource StudentApp.Resources.EnrollmentSettingSource
    resource StudentApp.Resources.EnrollmentSettingDestination
    resource StudentApp.Resources.Enrollment
    resource StudentApp.Resources.Enrollment.Version
    resource StudentApp.Resources.EnrollmentStudentDraft
    resource StudentApp.Resources.EnrollmentAddressDraft
    resource StudentApp.Resources.EnrollmentParentDraft
    resource StudentApp.Resources.StudentRelative
  end

  authorization do
    authorize :always
  end
end
