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
  engine: Oban.Engines.Lite,
  queues: [default: 10, news_digest: 5],
  repo: NostrBot.Repo,
  plugins: [
    {Oban.Plugins.Cron,
     crontab: [
       {"*/5 * * * *", NostrBot.NewsDigest.Workers.FiveMinWorker, max_attempts: 1},
       {"0 * * * *", NostrBot.NewsDigest.Workers.HourlyWorker, max_attempts: 1},
       {"0 0 * * *", NostrBot.NewsDigest.Workers.DailyWorker, max_attempts: 1},
       {"*/5 * * * *", NostrBot.Evangelist.Workers.SchedulerWorker, max_attempts: 1}
     ]}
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

# News Digest configuration
config :nostr_bot, NostrBot.NewsDigest,
  llm_model: "minimax/minimax-m2.1",
  llm_endpoint: "https://openrouter.ai/api/v1/chat/completions",
  five_min_context: 6,
  hourly_context: 3,
  daily_context: 4

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
