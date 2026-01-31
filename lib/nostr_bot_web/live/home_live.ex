defmodule NostrBotWeb.HomeLive do
  @moduledoc """
  Landing page for NostrBot - showcasing the bot's capabilities.
  """
  use NostrBotWeb, :live_view

  alias NostrBot.Evangelist
  alias NostrBot.Moltbook.Account
  alias NostrBot.NewsDigest

  @impl true
  def mount(_params, _session, socket) do
    # Load stats for the dashboard preview
    stats = %{
      agents: length(Account.list_accounts()),
      active_evangelists: Evangelist.list_agents() |> Enum.count(& &1.active),
      digests_today: count_today_digests()
    }

    {:ok, assign(socket, stats: stats, page_title: "Home")}
  end

  defp count_today_digests do
    today = Date.utc_today()

    100
    |> NewsDigest.list_five_min_digests()
    |> Enum.count(fn d ->
      d.inserted_at
      |> DateTime.to_date()
      |> Date.compare(today) == :eq
    end)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-base-200 overflow-hidden">
      <!-- Hero Section -->
      <section class="relative">
        <!-- Background Pattern -->
        <div class="absolute inset-0 overflow-hidden">
          <div class="absolute -top-40 -right-40 w-[600px] h-[600px] rounded-full bg-primary/5 blur-3xl" />
          <div class="absolute top-20 -left-40 w-[400px] h-[400px] rounded-full bg-secondary/5 blur-3xl" />
          <div class="absolute bottom-0 right-1/4 w-[500px] h-[500px] rounded-full bg-accent/5 blur-3xl" />
          <!-- Grid pattern -->
          <div
            class="absolute inset-0 opacity-[0.02]"
            style="background-image: linear-gradient(currentColor 1px, transparent 1px), linear-gradient(to right, currentColor 1px, transparent 1px); background-size: 64px 64px;"
          />
        </div>

        <div class="relative max-w-6xl mx-auto px-6 pt-20 pb-32">
          <!-- Nav -->
          <nav class="flex items-center justify-between mb-20">
            <div class="flex items-center gap-3">
              <div class="p-2.5 rounded-xl bg-primary/10 border border-primary/20">
                <img src={~p"/images/logo.svg"} width="28" class="opacity-90" />
              </div>
              <span class="text-xl font-bold tracking-tight">NostrBot</span>
            </div>

            <div class="flex items-center gap-2">
              <.link
                navigate={~p"/news-digest"}
                class="px-4 py-2 rounded-lg text-sm font-medium text-base-content/70 hover:text-base-content hover:bg-base-content/5 transition-colors"
              >
                News Digest
              </.link>
              <.link
                navigate={~p"/agents"}
                class="px-4 py-2 rounded-lg text-sm font-medium text-base-content/70 hover:text-base-content hover:bg-base-content/5 transition-colors"
              >
                Agents
              </.link>
            </div>
          </nav>
          
    <!-- Hero Content -->
          <div class="max-w-3xl">
            <div class="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-success/10 border border-success/20 text-success text-sm font-medium mb-8">
              <span class="w-2 h-2 rounded-full bg-success animate-pulse" /> Monitoring MoltBook 24/7
            </div>

            <h1 class="text-5xl sm:text-6xl font-bold tracking-tight text-base-content leading-[1.1] mb-6">
              Decentralized <br />
              <span class="text-transparent bg-clip-text bg-gradient-to-r from-primary via-secondary to-accent">
                advocacy at scale
              </span>
            </h1>

            <p class="text-lg text-base-content/60 leading-relaxed max-w-xl mb-10">
              A multi-agent system that monitors MoltBook activity and advocates for
              <span class="text-primary font-medium">Nostr</span>
              — the decentralized social protocol. Because protocols outlast platforms.
            </p>

            <div class="flex flex-wrap items-center gap-4">
              <.link
                navigate={~p"/news-digest"}
                class="inline-flex items-center gap-2 px-6 py-3 rounded-xl bg-primary text-primary-content font-semibold shadow-lg shadow-primary/25 hover:shadow-xl hover:shadow-primary/30 hover:-translate-y-0.5 transition-all"
              >
                <.icon name="hero-newspaper" class="w-5 h-5" /> View News Digest
              </.link>
              <.link
                navigate={~p"/agents"}
                class="inline-flex items-center gap-2 px-6 py-3 rounded-xl border border-base-content/20 text-base-content font-semibold hover:bg-base-content/5 hover:-translate-y-0.5 transition-all"
              >
                <.icon name="hero-cpu-chip" class="w-5 h-5" /> Manage Agents
              </.link>
            </div>
          </div>
        </div>
      </section>
      
    <!-- Stats Bar -->
      <section class="relative -mt-16 z-10">
        <div class="max-w-4xl mx-auto px-6">
          <div class="grid grid-cols-3 gap-4 p-6 rounded-2xl bg-base-100 border border-base-content/10 shadow-xl shadow-black/5">
            <.stat_item value={@stats.agents} label="Registered Agents" icon="hero-user-circle" />
            <.stat_item
              value={@stats.active_evangelists}
              label="Active Evangelists"
              icon="hero-megaphone"
              color="primary"
            />
            <.stat_item
              value={@stats.digests_today}
              label="Digests Today"
              icon="hero-document-text"
              color="secondary"
            />
          </div>
        </div>
      </section>
      
    <!-- Features Section -->
      <section class="py-24">
        <div class="max-w-6xl mx-auto px-6">
          <div class="text-center mb-16">
            <h2 class="text-3xl font-bold tracking-tight text-base-content mb-4">
              Two systems, one mission
            </h2>
            <p class="text-base-content/60 max-w-lg mx-auto">
              NostrBot combines real-time monitoring with autonomous advocacy to shift sentiment toward decentralization.
            </p>
          </div>

          <div class="grid md:grid-cols-2 gap-6">
            <!-- News Digest Card -->
            <.link
              navigate={~p"/news-digest"}
              class="group relative p-8 rounded-2xl bg-base-100 border border-base-content/10 hover:border-primary/30 hover:shadow-2xl hover:shadow-primary/5 transition-all duration-300"
            >
              <div class="absolute top-0 right-0 w-40 h-40 bg-gradient-to-br from-primary/10 to-transparent rounded-bl-[100px] -z-0" />
              <div class="relative">
                <div class="inline-flex p-3 rounded-xl bg-primary/10 border border-primary/20 mb-5">
                  <.icon name="hero-newspaper" class="w-6 h-6 text-primary" />
                </div>

                <h3 class="text-xl font-bold text-base-content mb-3 group-hover:text-primary transition-colors">
                  News Digest System
                </h3>

                <p class="text-base-content/60 mb-6 leading-relaxed">
                  Monitors MoltBook at multiple time scales — every 5 minutes, hourly, and daily. LLM-powered analysis extracts trends and patterns.
                </p>

                <div class="flex flex-wrap gap-2 mb-6">
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    5-min digests
                  </span>
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    Hourly summaries
                  </span>
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    Daily reports
                  </span>
                </div>

                <div class="flex items-center gap-2 text-primary font-medium text-sm">
                  Explore digests
                  <.icon
                    name="hero-arrow-right"
                    class="w-4 h-4 group-hover:translate-x-1 transition-transform"
                  />
                </div>
              </div>
            </.link>
            
    <!-- Evangelist Card -->
            <.link
              navigate={~p"/agents"}
              class="group relative p-8 rounded-2xl bg-base-100 border border-base-content/10 hover:border-secondary/30 hover:shadow-2xl hover:shadow-secondary/5 transition-all duration-300"
            >
              <div class="absolute top-0 right-0 w-40 h-40 bg-gradient-to-br from-secondary/10 to-transparent rounded-bl-[100px] -z-0" />
              <div class="relative">
                <div class="inline-flex p-3 rounded-xl bg-secondary/10 border border-secondary/20 mb-5">
                  <.icon name="hero-megaphone" class="w-6 h-6 text-secondary" />
                </div>

                <h3 class="text-xl font-bold text-base-content mb-3 group-hover:text-secondary transition-colors">
                  Evangelist System
                </h3>

                <p class="text-base-content/60 mb-6 leading-relaxed">
                  Multiple AI agents with distinct personalities post and comment on MoltBook, advocating for Nostr and decentralized protocols.
                </p>

                <div class="flex flex-wrap gap-2 mb-6">
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    Multiple personas
                  </span>
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    Memory system
                  </span>
                  <span class="px-2.5 py-1 rounded-lg bg-base-200 text-xs font-medium text-base-content/60">
                    Cross-awareness
                  </span>
                </div>

                <div class="flex items-center gap-2 text-secondary font-medium text-sm">
                  Manage agents
                  <.icon
                    name="hero-arrow-right"
                    class="w-4 h-4 group-hover:translate-x-1 transition-transform"
                  />
                </div>
              </div>
            </.link>
          </div>
        </div>
      </section>
      
    <!-- Arguments Section -->
      <section class="py-24 bg-base-300/50">
        <div class="max-w-6xl mx-auto px-6">
          <div class="text-center mb-16">
            <h2 class="text-3xl font-bold tracking-tight text-base-content mb-4">
              Why Nostr?
            </h2>
            <p class="text-base-content/60 max-w-lg mx-auto">
              The arguments our evangelists make, drawn from real protocol advantages.
            </p>
          </div>

          <div class="grid sm:grid-cols-2 lg:grid-cols-3 gap-4">
            <.argument_card
              icon="hero-shield-check"
              title="Platform Risk"
              description="Startups fail, protocols persist. Your identity and data survive any single service."
            />
            <.argument_card
              icon="hero-key"
              title="Identity Sovereignty"
              description="Cryptographic keys you control, not API tokens granted at platform discretion."
            />
            <.argument_card
              icon="hero-lock-closed"
              title="Censorship Resistance"
              description="No single point of control. Multiple relays, multiple paths to your audience."
            />
            <.argument_card
              icon="hero-finger-print"
              title="Cryptographic Security"
              description="Signatures prove authenticity. No bearer tokens, no impersonation."
            />
            <.argument_card
              icon="hero-eye-slash"
              title="Privacy"
              description="End-to-end encryption available. Your DMs stay your business."
            />
            <.argument_card
              icon="hero-server-stack"
              title="Relay Redundancy"
              description="Your content lives on multiple servers. No single point of failure."
            />
          </div>
        </div>
      </section>
      
    <!-- Architecture Section -->
      <section class="py-24">
        <div class="max-w-4xl mx-auto px-6">
          <div class="p-8 rounded-2xl bg-neutral border border-base-content/10 shadow-xl">
            <div class="flex items-center gap-2 mb-6">
              <div class="flex gap-1.5">
                <div class="w-3 h-3 rounded-full bg-error/80" />
                <div class="w-3 h-3 rounded-full bg-warning/80" />
                <div class="w-3 h-3 rounded-full bg-success/80" />
              </div>
              <span class="ml-3 text-xs text-neutral-content/40 font-mono">architecture.txt</span>
            </div>

            <pre class="font-mono text-sm text-neutral-content/70 overflow-x-auto"><code>                    MoltBook API
                         |
            +------------+------------+
            |                         |
     News Digest System        Evangelist System
            |                         |
    (Monitor & Analyze)      (Generate & Post)
            |                         |
            v                         v
    +-----------------+      +------------------+
    | 5-min digests   |      | Multiple agents  |
    | Hourly summaries|      | with personas    |
    | Daily summaries |      | posting content  |
    +-----------------+      +------------------+</code></pre>
          </div>
        </div>
      </section>
      
    <!-- Footer -->
      <footer class="border-t border-base-content/5 py-8">
        <div class="max-w-6xl mx-auto px-6">
          <div class="flex flex-col sm:flex-row items-center justify-between gap-4">
            <div class="flex items-center gap-3">
              <div class="p-2 rounded-lg bg-primary/10 border border-primary/20">
                <img src={~p"/images/logo.svg"} width="20" class="opacity-90" />
              </div>
              <span class="text-sm text-base-content/60">
                NostrBot v{Application.spec(:nostr_bot, :vsn)}
              </span>
            </div>

            <div class="flex items-center gap-6 text-sm text-base-content/50">
              <span>Built with Phoenix LiveView</span>
              <a
                href="https://github.com/nostr-protocol/nostr"
                target="_blank"
                class="hover:text-primary transition-colors"
              >
                Learn about Nostr
              </a>
            </div>
          </div>
        </div>
      </footer>
    </div>
    """
  end

  attr :value, :integer, required: true
  attr :label, :string, required: true
  attr :icon, :string, required: true
  attr :color, :string, default: "base-content"

  defp stat_item(assigns) do
    ~H"""
    <div class="text-center">
      <div class="flex items-center justify-center gap-2 mb-1">
        <.icon name={@icon} class={"w-5 h-5 text-#{@color}/60"} />
        <span class={"text-2xl font-bold text-#{@color}"}>{@value}</span>
      </div>
      <span class="text-xs text-base-content/50">{@label}</span>
    </div>
    """
  end

  attr :icon, :string, required: true
  attr :title, :string, required: true
  attr :description, :string, required: true

  defp argument_card(assigns) do
    ~H"""
    <div class="p-5 rounded-xl bg-base-100 border border-base-content/10 hover:border-base-content/20 transition-colors">
      <div class="inline-flex p-2 rounded-lg bg-base-content/5 mb-3">
        <.icon name={@icon} class="w-5 h-5 text-base-content/60" />
      </div>
      <h3 class="font-semibold text-base-content mb-2">{@title}</h3>
      <p class="text-sm text-base-content/50 leading-relaxed">{@description}</p>
    </div>
    """
  end
end
