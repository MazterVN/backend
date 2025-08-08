defmodule GradeApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource GradeApp.Resources.DaysOfWeek
    resource GradeApp.Resources.GradeLevel
    resource GradeApp.Resources.GradeType
    resource GradeApp.Resources.Grade
    resource GradeApp.Resources.MonthsOfYear
    resource GradeApp.Resources.ScoreType
    resource GradeApp.Resources.StudyYear
    resource GradeApp.Resources.CurrentStudyYear
    resource GradeApp.Resources.CurrentEnrollmentStudyYear
    resource GradeApp.Resources.Subject
    resource GradeApp.Resources.Relative
    resource GradeApp.Resources.DropReason
    resource GradeApp.Resources.RegisterReason
  end

  authorization do
    authorize :always
  end
end
