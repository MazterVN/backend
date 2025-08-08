# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :telegram,
  webserver: Telegram.WebServer.Bandit

config :sms, SmsWeb.Gettext, default_locale: "km"

config :ash_oban,
  pro?: false,
  authorize?: true,
  actor_persister: ObanJob.ActorPersister,
  debug_all_triggers?: false

config :sms, Oban,
  engine: Oban.Engines.Basic,
  notifier: Oban.Notifiers.Postgres,
  queues: [default: 10],
  repo: Sms.Repo,
  plugins: [{Oban.Plugins.Cron, []}]

config :ash_graphql, authorize_update_destroy_with_error?: true

config :ash,
  allow_forbidden_field_for_relationships_by_default?: true,
  include_embedded_source_by_default?: false,
  show_keysets_for_all_actions?: false,
  default_page_type: :keyset,
  policies: [
    # no_filter_static_forbidden_reads?: false,
    show_policy_breakdowns?: true,
    log_policy_breakdowns: :error
  ],
  keep_read_action_loads_when_loading?: false,
  default_actions_require_atomic?: false,
  read_action_after_action_hooks_in_order?: true,
  bulk_actions_default_to_errors?: true,
  require_atomic_by_default?: false

config :spark,
  formatter: [
    remove_parens?: true,
    "Ash.Resource": [
      section_order: [
        :authentication,
        :tokens,
        :postgres,
        :identities,
        :graphql,
        :resource,
        :code_interface,
        :actions,
        :policies,
        :pub_sub,
        :preparations,
        :changes,
        :validations,
        :multitenancy,
        :attributes,
        :relationships,
        :calculations,
        :aggregates
      ]
    ],
    "Ash.Domain": [
      section_order: [:graphql, :resources, :policies, :authorization, :domain, :execution]
    ]
  ]

config :sms,
  env: Mix.env(),
  placeholder_image: "https://s3bunny.b-cdn.net/pks-bucket-prod/placeholder.png",
  statics: [
    placeholder_image_s3_uri: "s3://pks-bucket-prod/placeholder.png",
    placeholder_image: "https://s3bunny.b-cdn.net/pks-bucket-prod/placeholder.png"
  ],
  default_student_role_id:
    if(Mix.env() == :dev,
      do: "fb41ab44-8113-4173-adb1-3a0aa3fb62d7",
      else: "fb41ab44-8113-4173-adb1-3a0aa3fb62d7"
    ),
  ecto_repos: [Sms.Repo],
  generators: [timestamp_type: :utc_datetime],
  ash_domains: [
    AccountApp.Api,
    ServiceApp.Api,
    StudentApp.Api,
    ParentApp.Api,
    MediaApp.Api,
    GradeScoreApp.Api,
    GradeApp.Api,
    AddressApp.Api,
    ExchangeApp.Api,
    DiscountApp.Api,
    FeatureApp.Api,
    IntervalApp.Api,
    BlogApp.Api,
    TimetableApp.Api,
    AttendanceApp.Api,
    EmployeeApp.Api,
    BuildingApp.Api,
    CMSApp.Api,
    ContactApp.Api,
    SmsApp.Api,
    VerifyDbBackupApp.Api,
    VersionApp.Api
  ]

# Configures the endpoint
config :sms, SmsWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: SmsWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Sms.PubSub,
  live_view: [signing_salt: "pUpN1WiB"]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
