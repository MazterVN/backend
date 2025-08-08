defmodule Sms.Auth.SupabaseConfig do
  def supabase_audience, do: Application.get_env(:sms, :supabase)[:audience]

  def supabase_base_url do
    Application.get_env(:sms, :supabase)[:url] <> "/auth/v1"
  end
end
