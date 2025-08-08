defimpl AshGraphql.Error, for: Sms.Util.Ash.GeneralError do
  def to_error(error) do
    %{
      message: error.message,
      short_message: error.message,
      code: "general_error",
      vars: Map.new(error.vars),
      fields: [error.field]
    }
  end
end
