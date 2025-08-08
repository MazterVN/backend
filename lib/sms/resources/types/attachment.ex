defmodule Sms.Resources.Types.Attachment do
  use Ash.Type.NewType,
    subtype_of: :map,
    constraints: [
      fields: [
        id: [
          type: :uuid,
          allow_nil?: false
        ],
        resource_id: [
          type: :uuid
        ],
        bucket: [
          type: :string,
          allow_nil?: false
        ],
        key: [
          type: :string,
          allow_nil?: false
        ],
        note: [
          type: :string
        ],
        namespace: [
          type: :string
        ]
      ]
    ]

  def graphql_type(_), do: :custom_attachment_type
  def graphql_input_type(_), do: :custom_attachment_type_input
end
