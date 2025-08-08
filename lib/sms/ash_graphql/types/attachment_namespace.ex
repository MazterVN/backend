defmodule AshGraphql.Types.AttachmentNamespace do
  @list [:all, :blog_thumbnail, :blog_attachment, :enrollment_payment, :student_image]
  use Ash.Type.Enum, values: @list

  def graphql_type(_), do: :attachment_namespace
  def graphql_input_type(_), do: :attachment_namespace
end
