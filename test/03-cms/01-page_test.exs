defmodule Test.CMS.PageTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_upsert_cms_page()

  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      title: "Test CMS Page",
      slug: "test-cms-page",
      markdown: "### Hello from Tester"
    }
  }
  describe "working with cms_page feature by Tester Role" do
    test "create new record" do
      data =
        Absinthe.data(
          @create_doc,
          SmsWeb.GraphqlSchema,
          variables: @create_variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(@create_variables.input.id, data.result.id)
      assert_match(@create_variables.input.title, data.result.title)
      assert_match(@create_variables.input.slug, data.result.slug)
      assert_match(@create_variables.input.markdown, data.result.markdown)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_cms_pages()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [:id, :title, :markdown, :slug])
    end

    test "search by title" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_cms_pages()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(["title"], @create_variables.input.title),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_field_in_results(data.results, :title, @create_variables.input.title)
    end

    test "edit data by id" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.edit_cms_page()

      variables = %{
        id: @create_variables.input.id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [:id, :title, :markdown, :slug])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_upsert_cms_page()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          title: "Test CMS Page",
          slug: "test-cms-page",
          markdown: "### Hello from Tester"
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
      assert_match(variables.input.title, data.result.title)
      assert_match(variables.input.slug, data.result.slug)
      assert_match(variables.input.markdown, data.result.markdown)
    end
  end
end
