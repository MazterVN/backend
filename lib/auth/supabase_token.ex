defmodule Sms.Supabase.Token do
  @moduledoc """
  Customizes the Joken config to verify and validate claims.
  """
  use Joken.Config
  alias Sms.Auth.SupabaseConfig

  @impl true
  def token_config do
    # default_claims(skip: [:aud, :iss])
    default_claims()
    |> add_claim("iss", nil, &(&1 == iss()))
    |> add_claim("aud", nil, &(&1 == aud()))
  end

  defp iss(), do: SupabaseConfig.supabase_base_url()
  defp aud(), do: SupabaseConfig.supabase_audience()
end
