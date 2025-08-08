defmodule Helper.ParamsConverter do
  def from_string_map(params) do
    for {key, value} <- params, into: %{} do
      {String.to_atom(Macro.underscore(key)), value}
    end
  end
end
