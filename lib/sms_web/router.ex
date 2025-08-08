defmodule SmsWeb.Router do
  use SmsWeb, :router

  pipeline :api do
    plug(:accepts, ["json"])
    plug(:fetch_session)
    plug(SmsWeb.Router.Plug.AssignAppSettings)
    plug(SmsWeb.Router.Plug.LoadAuthentication)
    plug(SmsWeb.Router.Plug.SetContext)
  end

  pipeline :graphql do
    plug(:fetch_session)
    plug(SmsWeb.Router.Plug.AssignAppSettings)
    plug(SmsWeb.Router.Plug.LoadAuthentication)
    plug(SmsWeb.Router.Plug.SetContext)
    plug(AshGraphql.Plug)
  end

  scope "/gql" do
    pipe_through [:graphql]

    forward "/playground", Absinthe.Plug.GraphiQL,
      schema: Module.concat(["SmsWeb.GraphqlSchema"]),
      interface: :playground

    forward "/", Absinthe.Plug, schema: Module.concat(["SmsWeb.GraphqlSchema"])
  end

  scope "/", SmsWeb do
    pipe_through([:api])
    post("/api-authorize", PageController, :api_authorize)
  end

  scope "/", SmsWeb do
    pipe_through(:api)
    post("/api-logout", PageController, :api_logout)
    post("/upload", PageController, :upload)
    get("/api-protected", PageController, :api_protected)
    get("/", PageController, :health)
    get("/health", PageController, :health)
    get("/connected-nodes", PageController, :connected_nodes)
    post("/filemanager/s3-copy", FileManagerController, :s3_copy)
    post("/api/documenteditor/SaveToS3", DocumentEditorController, :save_to_s3)
  end
end
