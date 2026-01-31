import Config

config :nostr_bot,
  ecto_repos: [NostrBot.Repo],
  generators: [timestamp_type: :utc_datetime, binary_id: true]

# Configures the endpoint
config :nostr_bot, NostrBotWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: NostrBotWeb.ErrorHTML, json: NostrBotWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: NostrBot.PubSub,
  live_view: [signing_salt: "fH5O9hlP"]

config :nostr_bot, Oban,
  engine: Oban.Engines.Basic,
  queues: [default: 10],
  repo: NostrBot.Repo,
  plugins: [
    {Oban.Plugins.Cron, crontab: []}
  ]

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.27.2",
  nostr_bot: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.1.18",
  nostr_bot: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configures Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, JSON

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
