defmodule GradeScoreApp.Api do
  use Ash.Domain,
    extensions: [
      AshGraphql.Domain,
      AshPaperTrail.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource GradeScoreApp.Resources.GpaCondition
    resource GradeScoreApp.Resources.GpaConditionDetail
    resource GradeScoreApp.Resources.GradeScoreTemplate
    resource GradeScoreApp.Resources.GradeScore
    resource GradeScoreApp.Resources.SemesterGradeScore
    resource GradeScoreApp.Resources.GradeScore.Version
    resource GradeScoreApp.Resources.SubjectGroupingServiceDetail
    resource GradeScoreApp.Resources.SubjectGrouping
    resource GradeScoreApp.Resources.SubjectGroupingDetail
    resource GradeScoreApp.Resources.GradeScoreTemplateDetail
  end

  authorization do
    authorize :always
  end
end
