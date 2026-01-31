defmodule NostrBot.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      NostrBotWeb.Telemetry,
      NostrBot.Repo,
      {Ecto.Migrator,
       repos: Application.fetch_env!(:nostr_bot, :ecto_repos), skip: skip_migrations?()},
      {DNSCluster, query: Application.get_env(:nostr_bot, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: NostrBot.PubSub},
      {Oban, Application.fetch_env!(:nostr_bot, Oban)},
      NostrBotWeb.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: NostrBot.Supervisor)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    NostrBotWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  defp skip_migrations?() do
    # By default, sqlite migrations are run when using a release
    System.get_env("RELEASE_NAME") == nil
  end
end
