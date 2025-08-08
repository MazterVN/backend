defmodule MediaApp.Api do
  use Ash.Domain,
    extensions: [
      AshPaperTrail.Domain,
      AshGraphql.Domain
    ]

  graphql do
    authorize? true
  end

  resources do
    resource MediaApp.Resources.Folder
    resource MediaApp.Resources.File
    resource MediaApp.Resources.S3Sync
    resource MediaApp.Resources.Attachment
    resource MediaApp.Resources.ImagePropertySetting
  end

  authorization do
    authorize :always
  end
end
