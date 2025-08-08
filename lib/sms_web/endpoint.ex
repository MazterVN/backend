defmodule SmsWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :sms
  socket "/ws/gql", SmsWeb.GraphqlSocket, websocket: true, longpoll: true
  use Absinthe.Phoenix.Endpoint

  if Application.compile_env(:sms, :sandbox) do
    plug(Phoenix.Ecto.SQL.Sandbox,
      at: "/sandbox",
      repo: Sms.Repo,
      timeout: 900_000,
      header: "x-sandbox"
    )
  end

  # The session will be stored in the cookie and signed,
  # this means its contents can be read but not tampered with.
  # Set :encryption_salt if you would also like to encrypt it.
  @session_options [
    store: :cookie,
    max_age: 24 * 60 * 60 * 37,
    key: "_sms_key",
    signing_salt: "FvrtPAMn",
    same_site: "Lax"
  ]

  socket("/socket", SmsWeb.UserSocket,
    websocket: true,
    longpoll: false
  )

  # socket "/live", Phoenix.LiveView.Socket,
  #   websocket: [connect_info: [session: @session_options]],
  #   longpoll: [connect_info: [session: @session_options]]

  # Serve at "/" the static files from "priv/static" directory.
  #
  # You should set gzip to true if you are running phx.digest
  # when deploying your static files in production.
  plug Plug.Static,
    at: "/",
    from: :sms,
    gzip: false,
    only: SmsWeb.static_paths()

  # Code reloading can be explicitly enabled under the
  # :code_reloader configuration of your endpoint.
  if code_reloading? do
    plug Phoenix.CodeReloader
    plug Phoenix.Ecto.CheckRepoStatus, otp_app: :sms
  end

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json, Absinthe.Plug.Parser],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options

  plug(CORSPlug,
    origin: [
      if(Application.compile_env(:sms, :env) in [:dev, :test],
        do: "http://localhost:3000",
        else: "https://pks.edu.kh"
      ),
      "https://pks.edu.kh",
      "https://sms.pks.edu.kh",
      "https://cloudware.com.kh",
      "//*.pks.edu.kh",
      "//*.cloudware.com.kh"
    ],
    credentials: true,
    headers: [
      "X-Id-Token",
      "X-Language",
      "X-Timezone",
      "Authorization",
      "Content-Type",
      "Accept",
      "Origin",
      "User-Agent",
      "DNT",
      "Cache-Control",
      "X-Mx-ReqToken",
      "Keep-Alive",
      "X-Requested-With",
      "If-Modified-Since",
      "X-CSRF-Token"
    ]
  )

  plug SmsWeb.Router
end
