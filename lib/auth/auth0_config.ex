defmodule Sms.Auth.Auth0Config do
  def auth0_audience, do: Application.get_env(:sms, :auth0)[:audience]

  def auth0_base_url do
    Application.get_env(:sms, :auth0)[:domain] <> "/"
  end
end
