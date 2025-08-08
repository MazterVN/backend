defmodule Test.Settings.CurrentStudyYearTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @study_year_doc GeneratedGraphQL.create_related_study_year()

  @study_year_id Ash.UUID.generate()
  @begins_at "2025-01-01"
  @ends_at "2026-01-01"
  @study_year_name_km "២០២៥-២០២៦"
  @study_year_name_en "2025-2026"
  @study_year_variables %{
    input: %{
      id: @study_year_id,
      name: "Master Record",
      language: "KM",
      begins_at: @begins_at,
      ends_at: @ends_at,
      study_years: [
        %{
          id: Ash.UUID.generate(),
          name: @study_year_name_km,
          language: "KM",
          begins_at: @begins_at,
          ends_at: @ends_at
        },
        %{
          id: Ash.UUID.generate(),
          name: @study_year_name_en,
          language: "EN",
          begins_at: @begins_at,
          ends_at: @ends_at
        }
      ]
    }
  }

  describe("working with current_study_year feature by Tester Role") do
    test "set current study year" do
      Factory.seed(@study_year_doc, @study_year_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_current_study_year()

      variables = %{
        input: %{
          id: Ash.UUID.generate(),
          study_year_id: @study_year_id
        }
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(variables.input.id, data.result.id)
      assert_match(variables.input.study_year_id, data.result.study_year_id)
    end
  end
end
