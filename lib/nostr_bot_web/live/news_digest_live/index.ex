defmodule NostrBotWeb.NewsDigestLive.Index do
  @moduledoc """
  LiveView for monitoring news digest activity.

  Shows real-time updates of digest processing, history browsing,
  and account management.
  """
  use NostrBotWeb, :live_view

  alias NostrBot.NewsDigest
  alias NostrBot.NewsDigest.Broadcaster
  alias NostrBot.Moltbook.Account

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Broadcaster.subscribe()
    end

    accounts = Account.list_accounts()
    selected_account = NewsDigest.get_selected_account()

    socket =
      socket
      |> assign(:page_title, "News Digest Monitor")
      |> assign(:accounts, accounts)
      |> assign(:selected_account, selected_account)
      |> assign(:active_tab, :five_min)
      |> assign(:activity_log, [])
      |> load_digests()

    {:ok, socket}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    tab =
      case params["tab"] do
        "hourly" -> :hourly
        "daily" -> :daily
        _ -> :five_min
      end

    {:noreply, assign(socket, :active_tab, tab)}
  end

  @impl true
  def handle_event("select_account", %{"account_id" => account_id}, socket) do
    case Account.get_account(account_id) do
      nil ->
        {:noreply, put_flash(socket, :error, "Account not found")}

      account ->
        NewsDigest.set_selected_account(account)
        {:noreply, assign(socket, :selected_account, account)}
    end
  end

  @impl true
  def handle_event("change_tab", %{"tab" => tab}, socket) do
    {:noreply, push_patch(socket, to: ~p"/news-digest?tab=#{tab}")}
  end

  # PubSub handlers for real-time updates
  @impl true
  def handle_info({:digest_started, level, id, time}, socket) do
    entry = %{
      type: :started,
      level: level,
      id: id,
      time: time,
      message: "#{format_level(level)} digest started"
    }

    socket =
      socket
      |> update(:activity_log, &[entry | Enum.take(&1, 49)])
      |> load_digests()

    {:noreply, socket}
  end

  @impl true
  def handle_info({:tool_call, id, tool_name, _args, time}, socket) do
    entry = %{
      type: :tool_call,
      id: id,
      time: time,
      message: "Tool called: #{tool_name}"
    }

    socket = update(socket, :activity_log, &[entry | Enum.take(&1, 49)])
    {:noreply, socket}
  end

  @impl true
  def handle_info({:digest_complete, level, id, status, time}, socket) do
    entry = %{
      type: :complete,
      level: level,
      id: id,
      status: status,
      time: time,
      message: "#{format_level(level)} digest #{status}"
    }

    socket =
      socket
      |> update(:activity_log, &[entry | Enum.take(&1, 49)])
      |> load_digests()

    {:noreply, socket}
  end

  @impl true
  def handle_info({:status_update, _id, _status, _time}, socket) do
    # Silently handle status updates
    {:noreply, socket}
  end

  defp load_digests(socket) do
    socket
    |> assign(:five_min_digests, NewsDigest.list_five_min_digests(20))
    |> assign(:hourly_summaries, NewsDigest.list_hourly_summaries(20))
    |> assign(:daily_summaries, NewsDigest.list_daily_summaries(20))
  end

  defp format_level(:five_min), do: "5-minute"
  defp format_level(:hourly), do: "Hourly"
  defp format_level(:daily), do: "Daily"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="min-h-screen bg-gradient-to-br from-base-300 via-base-200 to-base-300">
        <div class="max-w-6xl mx-auto px-6 py-8">
          <!-- Header -->
          <header class="mb-10">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
              <div>
                <div class="flex items-center gap-3 mb-2">
                  <div class="p-2 rounded-xl bg-primary/10 border border-primary/20">
                    <.icon name="hero-newspaper" class="w-6 h-6 text-primary" />
                  </div>
                  <h1 class="text-3xl font-bold tracking-tight text-base-content">
                    News Digest
                  </h1>
                </div>
                <p class="text-base-content/60 text-sm">
                  Real-time monitoring and digest history
                </p>
              </div>

              <form phx-change="select_account">
                <div class="dropdown dropdown-end">
                  <div class="flex items-center gap-3 px-4 py-2.5 rounded-xl bg-base-100 border border-base-content/10 shadow-lg shadow-black/5">
                    <div class="flex items-center gap-2">
                      <.icon name="hero-user-circle" class="w-5 h-5 text-base-content/40" />
                      <select
                        name="account_id"
                        class="bg-transparent text-sm font-medium text-base-content focus:outline-none cursor-pointer pr-2"
                      >
                        <option value="" class="bg-base-100">Select account...</option>
                        <%= for account <- @accounts do %>
                          <option
                            value={account.id}
                            selected={@selected_account && @selected_account.id == account.id}
                            class="bg-base-100"
                          >
                            {account.name}
                            <%= if account.status == :pending_claim do %>
                              (pending)
                            <% end %>
                          </option>
                        <% end %>
                      </select>
                    </div>
                    <%= if @selected_account do %>
                      <div class={[
                        "w-2 h-2 rounded-full",
                        if(@selected_account.status == :claimed,
                          do: "bg-success animate-pulse",
                          else: "bg-warning"
                        )
                      ]} />
                    <% end %>
                  </div>
                </div>
              </form>
            </div>

            <%= if !@selected_account do %>
              <div class="mt-4 p-4 rounded-xl bg-warning/10 border border-warning/20 flex items-center gap-3">
                <.icon name="hero-exclamation-triangle" class="w-5 h-5 text-warning flex-shrink-0" />
                <p class="text-sm text-base-content/80">
                  No account selected.
                  <.link navigate={~p"/agents"} class="text-primary hover:underline font-medium">
                    Register a new one
                  </.link>
                  to start collecting digests.
                </p>
              </div>
            <% end %>
          </header>
          
    <!-- Activity Terminal -->
          <section class="mb-10">
            <div class="flex items-center gap-2 mb-4">
              <div class="w-1.5 h-1.5 rounded-full bg-success animate-pulse" />
              <h2 class="text-lg font-semibold text-base-content">Live Activity</h2>
            </div>

            <div class="relative overflow-hidden rounded-2xl border border-base-content/10 bg-neutral shadow-xl shadow-black/20">
              <!-- Terminal header -->
              <div class="flex items-center gap-2 px-4 py-3 bg-neutral border-b border-base-content/5">
                <div class="flex gap-1.5">
                  <div class="w-3 h-3 rounded-full bg-error/80" />
                  <div class="w-3 h-3 rounded-full bg-warning/80" />
                  <div class="w-3 h-3 rounded-full bg-success/80" />
                </div>
                <span class="ml-3 text-xs text-neutral-content/40 font-mono">activity.log</span>
              </div>
              
    <!-- Terminal content -->
              <div class="p-4 h-52 overflow-y-auto font-mono text-sm">
                <%= if Enum.empty?(@activity_log) do %>
                  <div class="flex items-center gap-2 text-neutral-content/30">
                    <span class="inline-block w-2 h-4 bg-primary animate-pulse" />
                    <span>Waiting for activity...</span>
                  </div>
                <% else %>
                  <div class="space-y-1">
                    <%= for entry <- @activity_log do %>
                      <div class="flex items-start gap-3 group hover:bg-base-content/5 -mx-2 px-2 py-0.5 rounded transition-colors">
                        <span class="text-neutral-content/30 select-none">
                          {Calendar.strftime(entry.time, "%H:%M:%S")}
                        </span>
                        <span class={activity_icon_class(entry.type)}>
                          {activity_icon(entry.type)}
                        </span>
                        <span class={activity_text_class(entry.type)}>
                          {entry.message}
                        </span>
                      </div>
                    <% end %>
                  </div>
                <% end %>
              </div>
            </div>
          </section>
          
    <!-- Digest Section -->
          <section>
            <!-- Tab Navigation -->
            <div class="flex items-center gap-2 mb-6 p-1.5 rounded-2xl bg-base-100 border border-base-content/10 w-fit shadow-lg shadow-black/5">
              <.tab_button
                active={@active_tab == :five_min}
                tab="five_min"
                icon="hero-bolt"
                label="5-Minute"
                count={length(@five_min_digests)}
              />
              <.tab_button
                active={@active_tab == :hourly}
                tab="hourly"
                icon="hero-clock"
                label="Hourly"
                count={length(@hourly_summaries)}
              />
              <.tab_button
                active={@active_tab == :daily}
                tab="daily"
                icon="hero-calendar"
                label="Daily"
                count={length(@daily_summaries)}
              />
            </div>
            
    <!-- Digest Cards -->
            <div class="space-y-3">
              <%= case @active_tab do %>
                <% :five_min -> %>
                  <%= if Enum.empty?(@five_min_digests) do %>
                    <.empty_state level="5-minute" />
                  <% else %>
                    <%= for digest <- @five_min_digests do %>
                      <.digest_card digest={digest} level={:five_min} />
                    <% end %>
                  <% end %>
                <% :hourly -> %>
                  <%= if Enum.empty?(@hourly_summaries) do %>
                    <.empty_state level="hourly" />
                  <% else %>
                    <%= for summary <- @hourly_summaries do %>
                      <.digest_card digest={summary} level={:hourly} />
                    <% end %>
                  <% end %>
                <% :daily -> %>
                  <%= if Enum.empty?(@daily_summaries) do %>
                    <.empty_state level="daily" />
                  <% else %>
                    <%= for summary <- @daily_summaries do %>
                      <.digest_card digest={summary} level={:daily} />
                    <% end %>
                  <% end %>
              <% end %>
            </div>
          </section>
        </div>
      </div>
    </Layouts.app>
    """
  end

  attr :active, :boolean, required: true
  attr :tab, :string, required: true
  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :count, :integer, required: true

  defp tab_button(assigns) do
    ~H"""
    <button
      phx-click="change_tab"
      phx-value-tab={@tab}
      class={[
        "flex items-center gap-2 px-4 py-2.5 rounded-xl text-sm font-medium transition-all duration-200",
        if(@active,
          do: "bg-primary text-primary-content shadow-md shadow-primary/25",
          else: "text-base-content/60 hover:text-base-content hover:bg-base-200"
        )
      ]}
    >
      <.icon name={@icon} class="w-4 h-4" />
      <span>{@label}</span>
      <span class={[
        "px-2 py-0.5 rounded-full text-xs font-bold",
        if(@active,
          do: "bg-primary-content/20 text-primary-content",
          else: "bg-base-content/10 text-base-content/60"
        )
      ]}>
        {@count}
      </span>
    </button>
    """
  end

  attr :level, :string, required: true

  defp empty_state(assigns) do
    ~H"""
    <div class="flex flex-col items-center justify-center py-16 px-8 rounded-2xl border-2 border-dashed border-base-content/10 bg-base-100/50">
      <div class="p-4 rounded-full bg-base-content/5 mb-4">
        <.icon name="hero-inbox" class="w-8 h-8 text-base-content/30" />
      </div>
      <p class="text-base-content/50 text-sm font-medium">No {@level} digests yet</p>
      <p class="text-base-content/30 text-xs mt-1">
        Digests will appear here as they're processed
      </p>
    </div>
    """
  end

  defp activity_icon(:started), do: ">"
  defp activity_icon(:tool_call), do: "$"
  defp activity_icon(:complete), do: "+"
  defp activity_icon(_), do: "-"

  defp activity_icon_class(:started), do: "text-info font-bold"
  defp activity_icon_class(:tool_call), do: "text-warning font-bold"
  defp activity_icon_class(:complete), do: "text-success font-bold"
  defp activity_icon_class(_), do: "text-neutral-content/50"

  defp activity_text_class(:started), do: "text-info"
  defp activity_text_class(:tool_call), do: "text-warning/80"
  defp activity_text_class(:complete), do: "text-success"
  defp activity_text_class(_), do: "text-neutral-content/60"

  attr :digest, :map, required: true
  attr :level, :atom, required: true

  defp digest_card(assigns) do
    ~H"""
    <.link
      navigate={~p"/news-digest/#{@level}/#{@digest.id}"}
      class="group block p-5 rounded-2xl bg-base-100 border border-base-content/10 hover:border-primary/30 hover:shadow-xl hover:shadow-primary/5 transition-all duration-300"
    >
      <div class="flex items-start justify-between gap-4">
        <div class="flex-1 min-w-0">
          <div class="flex items-center gap-3 mb-2">
            <.status_badge status={@digest.status} />
            <span class="text-sm text-base-content/50 font-mono">
              {format_time_range(@digest.period_start, @digest.period_end)}
            </span>
          </div>
          <%= if @digest.summary do %>
            <p class="text-sm text-base-content/70 line-clamp-2 leading-relaxed">
              {String.slice(@digest.summary || "", 0, 200)}
              <%= if String.length(@digest.summary || "") > 200 do %>
                <span class="text-base-content/40">...</span>
              <% end %>
            </p>
          <% else %>
            <p class="text-sm text-base-content/40 italic">No summary available</p>
          <% end %>
        </div>
        <div class="flex-shrink-0 p-2 rounded-lg bg-base-200 group-hover:bg-primary/10 group-hover:text-primary transition-colors">
          <.icon name="hero-arrow-right" class="w-4 h-4" />
        </div>
      </div>
    </.link>
    """
  end

  attr :status, :atom, required: true

  defp status_badge(assigns) do
    {bg, text, icon} = status_style(assigns.status)
    assigns = assign(assigns, bg: bg, text: text, icon: icon)

    ~H"""
    <span class={[
      "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-semibold",
      @bg,
      @text
    ]}>
      <.icon name={@icon} class="w-3 h-3" />
      {format_status(@status)}
    </span>
    """
  end

  defp status_style(:complete), do: {"bg-success/15", "text-success", "hero-check-circle"}
  defp status_style(:failed), do: {"bg-error/15", "text-error", "hero-x-circle"}
  defp status_style(:analyzing), do: {"bg-info/15", "text-info", "hero-sparkles"}
  defp status_style(:gathering), do: {"bg-warning/15", "text-warning", "hero-arrow-path"}
  defp status_style(_), do: {"bg-base-content/10", "text-base-content/60", "hero-minus-circle"}

  defp format_status(:complete), do: "Complete"
  defp format_status(:failed), do: "Failed"
  defp format_status(:analyzing), do: "Analyzing"
  defp format_status(:gathering), do: "Gathering"
  defp format_status(status), do: Phoenix.Naming.humanize(status)

  defp format_time_range(start_time, end_time) do
    start_str = Calendar.strftime(start_time, "%b %d, %H:%M")
    end_str = Calendar.strftime(end_time, "%H:%M")
    "#{start_str} - #{end_str}"
  end
end
