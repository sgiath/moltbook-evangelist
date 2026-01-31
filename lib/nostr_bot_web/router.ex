defmodule NostrBotWeb.Router do
  use NostrBotWeb, :router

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

    get "/", PageController, :home
  end

  if Application.compile_env(:nostr_bot, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: NostrBotWeb.Telemetry
    end
  end
end
