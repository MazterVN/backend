defmodule ServiceApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource ServiceApp.Resources.Invoice
    resource ServiceApp.Resources.StudentService
    resource ServiceApp.Resources.StudentServiceScoreTemplateDetail
    resource ServiceApp.Resources.StudentServiceLog
    resource ServiceApp.Resources.StudentServiceLog.Version
    resource ServiceApp.Resources.StudentServiceLogReason
    resource ServiceApp.Resources.StudentService.Version
    resource ServiceApp.Resources.ServiceDetail
    resource ServiceApp.Resources.Service
    resource ServiceApp.Resources.ServiceName
    resource ServiceApp.Resources.ServiceType
    resource ServiceApp.Resources.StudentServiceTransfer
    resource ServiceApp.Resources.ServiceFee
    resource ServiceApp.Resources.Subscription
    resource ServiceApp.Resources.Payment
    resource ServiceApp.Resources.PaymentInfo
  end

  authorization do
    authorize :always
  end
end
