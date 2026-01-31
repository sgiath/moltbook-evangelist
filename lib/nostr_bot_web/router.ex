defmodule NostrBotWeb.Router do
  use NostrBotWeb, :router

  import Oban.Web.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {NostrBotWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", NostrBotWeb do
    pipe_through :browser

    live "/", HomeLive, :index
    oban_dashboard("/oban", resolver: SignalWeb.ObanResolver)

    live "/agents", AgentsLive, :index
    live "/agents/:id", AgentDetailLive, :show
    live "/news-digest", NewsDigestLive.Index, :index
    live "/news-digest/:level/:id", NewsDigestLive.Show, :show
  end

  if Application.compile_env(:nostr_bot, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: NostrBotWeb.Telemetry
    end
  end
end
