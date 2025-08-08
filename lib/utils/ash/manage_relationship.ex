defmodule Sms.Util.AshManageRelationship do
  @type type :: :update_and_create

  @spec opts(type()) :: Keyword.t()
  def opts(:update_and_create) do
    [
      on_lookup: :relate,
      on_no_match: :create
    ]
  end
end
