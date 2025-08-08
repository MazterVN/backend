alias Ash.Query
require Ash.Query
# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Sms.Repo.insert!(%Sms.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

# Remove all trackers' resource from permisson
#
actor =
  Sms.actor()

resources = [
  "trackers",
  "trackers_versions",
  "languages",
  "languages_versions",
  "tokens"
]

AccountApp.Resources.Permission
|> Query.filter(resource in ^resources)
|> Ash.read!(actor: actor)
|> Enum.each(&Ash.destroy!(&1, actor: actor))
