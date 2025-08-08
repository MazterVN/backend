defmodule Sample.Module do
  require Ash.Query
  alias GradeScoreApp.Resources.GradeScore
  alias Ash.Query

  def run() do
    # access_token =
    #   "eyJhbGciOiJIUzI1NiIsImtpZCI6IkM4OTFRK2FmSi9CaFpjQ2ciLCJ0eXAiOiJKV1QifQ.eyJpc3MiOiJodHRwczovL2xxaGZtYnJrdXVibGtqbHRmZ3p2LnN1cGFiYXNlLmNvL2F1dGgvdjEiLCJzdWIiOiIzZDcwMjJjOS0wNTRhLTQ0NDQtOWRjOC0zNjY5NmI3ZGI1NzQiLCJhdWQiOiJhdXRoZW50aWNhdGVkIiwiZXhwIjoxNzQ4NDk0Nzk4LCJpYXQiOjE3NDg0OTExOTgsImVtYWlsIjoiYm9yb3NsaWRhMTZAZ21haWwuY29tIiwicGhvbmUiOiIiLCJhcHBfbWV0YWRhdGEiOnsicHJvdmlkZXIiOiJnb29nbGUiLCJwcm92aWRlcnMiOlsiZ29vZ2xlIl19LCJ1c2VyX21ldGFkYXRhIjp7ImF2YXRhcl91cmwiOiJodHRwczovL2xoMy5nb29nbGV1c2VyY29udGVudC5jb20vYS9BQ2c4b2NLNGNpemYzb3hUeTh6eXlPeUlEVE1lTEdlT3BuX3NZNFBCXzZzVF9BT0kwUllJV0phUD1zOTYtYyIsImVtYWlsIjoiYm9yb3NsaWRhMTZAZ21haWwuY29tIiwiZW1haWxfdmVyaWZpZWQiOnRydWUsImZ1bGxfbmFtZSI6IlR1biBDaGFtIFJvZXVuIiwiaXNzIjoiaHR0cHM6Ly9hY2NvdW50cy5nb29nbGUuY29tIiwibmFtZSI6IlR1biBDaGFtIFJvZXVuIiwicGhvbmVfdmVyaWZpZWQiOmZhbHNlLCJwaWN0dXJlIjoiaHR0cHM6Ly9saDMuZ29vZ2xldXNlcmNvbnRlbnQuY29tL2EvQUNnOG9jSzRjaXpmM294VHk4enl5T3lJRFRNZUxHZU9wbl9zWTRQQl82c1RfQU9JMFJZSVdKYVA9czk2LWMiLCJwcm92aWRlcl9pZCI6IjEwNTg5MDczNTYyNzgxOTg1MjAxMyIsInN1YiI6IjEwNTg5MDczNTYyNzgxOTg1MjAxMyJ9LCJyb2xlIjoiYXV0aGVudGljYXRlZCIsImFhbCI6ImFhbDEiLCJhbXIiOlt7Im1ldGhvZCI6Im9hdXRoIiwidGltZXN0YW1wIjoxNzQ4NDg3NTA1fV0sInNlc3Npb25faWQiOiI5NmRhZWY1ZS00YmFhLTQyZDUtODYxYS1iMzJjZjRjNjA5MDMiLCJpc19hbm9ueW1vdXMiOmZhbHNlfQ.MyFroxgWqxxSXpznfgBHY2mGHjAPxW-ZEw_beIGbxns"

    # Sms.Supabase.Token.verify_and_validate(access_token)
    GradeScore
    |> Query.filter(
      student_service.subject_grouping.id != subject_grouping_detail.subject_grouping_id
    )
    |> Query.select([:id])
    # |> Query.filter(score == 0)
    # |> Ash.count(actor: Sms.actor())
    # |> Query.limit(2)
    |> Ash.count!(actor: Sms.actor())

    # |> Enum.map(& &1.id)

    # GradeScore
    # |> Query.filter(
    #   student_service.subject_grouping.id != subject_grouping_detail.subject_grouping_id
    # )
    # |> Ash.read!(actor: Sms.actor())
    # |> Ash.bulk_destroy(:destroy, %{}, actor: Sms.actor(), return_errors?: true)
  end
end

# recompile; Sample.Module.run()
