defmodule AccountApp.Resources.User.Dsl.Actions.CurrentDatetime do
  use Ash.Resource.Actions.Implementation

  def run(_input, _opts, _context) do
    {:ok, Timex.now()}
  end
end
