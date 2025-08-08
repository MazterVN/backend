defmodule Test.CMS.BlogTest do
  use Sms.FeatureCase, async: true
  alias Sms.Factory

  @create_doc GeneratedGraphQL.create_related_upsert_cms_blog()

  @create_variables %{
    input: %{
      id: Ash.UUID.generate(),
      title: "Test Blog",
      slug: "test-blog",
      compartment: "PKS_MOBILE_HOME_PAGE",
      category: "ACTIVITY",
      markdown: "# Hello Blog Test",
      thumbnails: [
        %{
          id: Ash.UUID.generate(),
          bucket: "pks-bucket-prod",
          key: "uploads/90883cb3-0349-4197-a76e-9ff3dd9e55f0-test-dog.jpeg",
          namespace: "BLOG_THUMBNAIL"
        }
      ],
      attachments: [
        %{
          id: Ash.UUID.generate(),
          bucket: "pks-bucket-prod",
          key: "uploads/8be222ec-1e12-4378-abbe-d13e5dbff5b8-test-img.jpg",
          namespace: "BLOG_ATTACHMENT"
        }
      ]
    }
  }
  describe "working with cms_blog feature by Tester Role" do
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
      assert_match(@create_variables.input.compartment, data.result.compartment)
      assert_match(@create_variables.input.category, data.result.category)
      assert_match(@create_variables.input.markdown, data.result.markdown)

      list_struct_thumbnails = data.result.thumbnails
      list_map_thumbnails = @create_variables.input.thumbnails

      assert_list_map_with_list_struct(list_map_thumbnails, list_struct_thumbnails)

      list_struct_attachments = data.result.attachments
      list_map_attachments = @create_variables.input.attachments

      assert_list_map_with_list_struct(list_map_attachments, list_struct_attachments)
    end

    test "list" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_cms_blogs()

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: datamanager_config(),
          actor: test_actor(),
          context: %{language: :en}
        )

      assert_results_not_empty(data.results, [
        :id,
        :title,
        :slug,
        :author_email_or_phone,
        :author_name
      ])
    end

    test "search by title" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.list_cms_blogs()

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
      doc = GeneratedGraphQL.edit_cms_blog()

      variables = %{
        id: @create_variables.input.id
      }

      data =
        Absinthe.data(
          doc,
          SmsWeb.GraphqlSchema,
          variables: variables,
          actor: test_actor()
        )

      assert_match(variables.id, data.id)

      assert_result_not_empty(data, [
        :title,
        :markdown,
        :slug,
        :category,
        :compartment,
        :attachments,
        :thumbnails
      ])
    end

    test "update existing record" do
      Factory.seed(@create_doc, @create_variables, test_actor())
      doc = GeneratedGraphQL.create_related_upsert_cms_blog()

      variables = %{
        input: %{
          id: @create_variables.input.id,
          title: @create_variables.input.title <> " Update",
          slug: @create_variables.input.slug <> "-update",
          compartment: "PKS_MOBILE_HOME_PAGE",
          category: "EVENT",
          markdown: "# Update Blog",
          thumbnails: [
            %{
              id: Ash.UUID.generate(),
              bucket: "pks-bucket-prod",
              key: "uploads/7fa28bbc-8d5a-4347-9b09-900a5059024d-test-img.jpg",
              namespace: "BLOG_THUMBNAIL"
            }
          ],
          attachments: [
            %{
              id: Ash.UUID.generate(),
              bucket: "pks-bucket-prod",
              key: "uploads/1f93620f-796a-48ab-9e52-ac223d00bca0-test-dog.jpeg",
              namespace: "BLOG_ATTACHMENT"
            }
          ]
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
      assert_match(variables.input.compartment, data.result.compartment)
      assert_match(variables.input.category, data.result.category)
      assert_match(variables.input.markdown, data.result.markdown)

      list_struct_thumbnails = data.result.thumbnails
      list_map_thumbnails = variables.input.thumbnails

      assert_list_map_with_list_struct(list_map_thumbnails, list_struct_thumbnails)

      list_struct_attachments = data.result.attachments
      list_map_attachments = variables.input.attachments

      assert_list_map_with_list_struct(list_map_attachments, list_struct_attachments)
    end
  end
end
