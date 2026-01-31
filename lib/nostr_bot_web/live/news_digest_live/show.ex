defmodule NostrBotWeb.NewsDigestLive.Show do
  @moduledoc """
  LiveView for viewing a single digest's details.

  Shows the full summary, tool calls, raw data (for five-minute digests),
  and metadata.
  """
  use NostrBotWeb, :live_view
  use MDEx

  alias NostrBot.NewsDigest

  @impl true
  def mount(%{"level" => level, "id" => id}, _session, socket) do
    digest = load_digest(level, id)

    if digest do
      socket =
        socket
        |> assign(:page_title, "Digest Details")
        |> assign(:level, String.to_existing_atom(level))
        |> assign(:digest, digest)
        |> assign(:show_raw_data, false)

      {:ok, socket}
    else
      {:ok, push_navigate(socket, to: ~p"/news-digest")}
    end
  end

  @impl true
  def handle_event("toggle_raw_data", _, socket) do
    {:noreply, update(socket, :show_raw_data, &(!&1))}
  end

  defp load_digest("five_min", id), do: NewsDigest.get_five_min_digest(id)
  defp load_digest("hourly", id), do: NewsDigest.get_hourly_summary(id)
  defp load_digest("daily", id), do: NewsDigest.get_daily_summary(id)
  defp load_digest(_, _), do: nil

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="min-h-screen bg-gradient-to-br from-base-300 via-base-200 to-base-300">
        <div class="max-w-4xl mx-auto px-6 py-8">
          <!-- Back Navigation -->
          <div class="mb-8">
            <.link
              navigate={~p"/news-digest"}
              class="inline-flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium text-base-content/70 hover:text-base-content bg-base-100 border border-base-content/10 hover:border-primary/30 transition-all"
            >
              <.icon name="hero-arrow-left" class="w-4 h-4" /> Back to Monitor
            </.link>
          </div>
          
    <!-- Header -->
          <header class="mb-10">
            <div class="flex flex-col sm:flex-row sm:items-center gap-4 mb-3">
              <div class="flex items-center gap-3">
                <div class={[
                  "p-2.5 rounded-xl border",
                  level_icon_bg(@level)
                ]}>
                  <.icon name={level_icon(@level)} class="w-6 h-6" />
                </div>
                <h1 class="text-3xl font-bold tracking-tight text-base-content">
                  {format_level(@level)} Digest
                </h1>
              </div>
              <.status_badge status={@digest.status} />
            </div>
            <p class="text-base-content/60 font-mono text-sm">
              {format_time_range(@digest.period_start, @digest.period_end)}
            </p>
          </header>
          
    <!-- Summary Card -->
          <.section_card title="Summary" icon="hero-document-text" class="mb-6">
            <%= if @digest.summary do %>
              <div class="prose prose-sm max-w-none text-base-content/80 leading-relaxed">
                {render_markdown(@digest.summary)}
              </div>
            <% else %>
              <p class="text-base-content/40 italic">No summary available</p>
            <% end %>
          </.section_card>
          
    <!-- Error (if failed) -->
          <%= if @digest.error do %>
            <div class="mb-6 p-5 rounded-2xl bg-error/10 border border-error/20">
              <div class="flex items-center gap-2 mb-3">
                <.icon name="hero-exclamation-triangle" class="w-5 h-5 text-error" />
                <h2 class="text-lg font-semibold text-error">Error</h2>
              </div>
              <div class="p-4 rounded-xl bg-neutral">
                <code class="text-sm text-error/90 font-mono whitespace-pre-wrap">
                  {@digest.error}
                </code>
              </div>
            </div>
          <% end %>
          
    <!-- Tool Calls -->
          <.section_card
            title="Tool Calls"
            icon="hero-wrench-screwdriver"
            count={length(@digest.tool_calls || [])}
            class="mb-6"
          >
            <%= if Enum.empty?(@digest.tool_calls || []) do %>
              <p class="text-base-content/40 italic">No tool calls made</p>
            <% else %>
              <div class="overflow-hidden rounded-xl border border-base-content/10">
                <table class="min-w-full">
                  <thead class="bg-base-200">
                    <tr>
                      <th class="px-4 py-3 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">
                        Tool
                      </th>
                      <th class="px-4 py-3 text-left text-xs font-semibold text-base-content/60 uppercase tracking-wider">
                        Timestamp
                      </th>
                    </tr>
                  </thead>
                  <tbody class="divide-y divide-base-content/5">
                    <%= for call <- @digest.tool_calls || [] do %>
                      <tr class="hover:bg-base-content/5 transition-colors">
                        <td class="px-4 py-3">
                          <span class="inline-flex items-center gap-2 px-2.5 py-1 rounded-lg bg-primary/10 text-primary text-sm font-mono">
                            <.icon name="hero-code-bracket" class="w-3.5 h-3.5" />
                            {call["tool_name"]}
                          </span>
                        </td>
                        <td class="px-4 py-3 text-sm text-base-content/60 font-mono">
                          {call["timestamp"]}
                        </td>
                      </tr>
                    <% end %>
                  </tbody>
                </table>
              </div>
            <% end %>
          </.section_card>
          
    <!-- Raw Data (five-min only) -->
          <%= if @level == :five_min and @digest.raw_data do %>
            <.section_card title="Raw Data" icon="hero-code-bracket-square" class="mb-6">
              <div class="flex items-center justify-between mb-4">
                <p class="text-sm text-base-content/60">
                  Contains {map_size(@digest.raw_data)} sections
                </p>
                <button
                  phx-click="toggle_raw_data"
                  class="inline-flex items-center gap-2 px-3 py-1.5 rounded-lg text-sm font-medium bg-base-200 hover:bg-base-content/10 transition-colors"
                >
                  <.icon
                    name={if @show_raw_data, do: "hero-eye-slash", else: "hero-eye"}
                    class="w-4 h-4"
                  />
                  {if @show_raw_data, do: "Hide", else: "Show"}
                </button>
              </div>
              <%= if @show_raw_data do %>
                <div class="relative overflow-hidden rounded-xl border border-base-content/10 bg-neutral">
                  <div class="flex items-center gap-2 px-4 py-2.5 bg-neutral border-b border-base-content/5">
                    <div class="flex gap-1.5">
                      <div class="w-3 h-3 rounded-full bg-error/80" />
                      <div class="w-3 h-3 rounded-full bg-warning/80" />
                      <div class="w-3 h-3 rounded-full bg-success/80" />
                    </div>
                    <span class="ml-3 text-xs text-neutral-content/40 font-mono">raw_data.json</span>
                  </div>
                  <div class="p-4 overflow-auto max-h-96">
                    <pre class="text-xs font-mono text-neutral-content/80">{Jason.encode!(@digest.raw_data, pretty: true)}</pre>
                  </div>
                </div>
              <% end %>
            </.section_card>
          <% end %>
          
    <!-- Source References (hourly/daily) -->
          <%= if @level in [:hourly, :daily] do %>
            <.section_card title="Source References" icon="hero-link" class="mb-6">
              <% source_ids =
                if @level == :hourly, do: @digest.source_digest_ids, else: @digest.source_summary_ids %>
              <div class="flex items-center gap-3">
                <div class="p-2 rounded-lg bg-info/10">
                  <.icon name="hero-document-duplicate" class="w-5 h-5 text-info" />
                </div>
                <div>
                  <p class="text-sm font-medium text-base-content">
                    {length(source_ids || [])} sources
                  </p>
                  <p class="text-xs text-base-content/50">
                    {if @level == :hourly, do: "five-minute digests", else: "hourly summaries"}
                  </p>
                </div>
              </div>
            </.section_card>
          <% end %>
          
    <!-- Metadata & Timestamps Grid -->
          <div class="grid sm:grid-cols-2 gap-6">
            <!-- Metadata -->
            <.section_card title="Metadata" icon="hero-tag">
              <%= if @digest.metadata && map_size(@digest.metadata) > 0 do %>
                <dl class="space-y-3">
                  <%= for {key, value} <- @digest.metadata do %>
                    <div class="flex flex-col">
                      <dt class="text-xs font-medium text-base-content/50 uppercase tracking-wider">
                        {humanize_key(key)}
                      </dt>
                      <dd class="mt-1 text-sm text-base-content font-mono">
                        {format_metadata_value(value)}
                      </dd>
                    </div>
                  <% end %>
                </dl>
              <% else %>
                <p class="text-base-content/40 italic">No metadata</p>
              <% end %>
            </.section_card>
            
    <!-- Timestamps -->
            <.section_card title="Timestamps" icon="hero-clock">
              <dl class="space-y-3">
                <div class="flex flex-col">
                  <dt class="text-xs font-medium text-base-content/50 uppercase tracking-wider">
                    Created
                  </dt>
                  <dd class="mt-1 text-sm text-base-content font-mono">
                    {Calendar.strftime(@digest.inserted_at, "%b %d, %Y %H:%M:%S")}
                  </dd>
                </div>
                <div class="flex flex-col">
                  <dt class="text-xs font-medium text-base-content/50 uppercase tracking-wider">
                    Updated
                  </dt>
                  <dd class="mt-1 text-sm text-base-content font-mono">
                    {Calendar.strftime(@digest.updated_at, "%b %d, %Y %H:%M:%S")}
                  </dd>
                </div>
              </dl>
            </.section_card>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  attr :title, :string, required: true
  attr :icon, :string, required: true
  attr :count, :integer, default: nil
  attr :class, :string, default: ""
  slot :inner_block, required: true

  defp section_card(assigns) do
    ~H"""
    <section class={[
      "p-6 rounded-2xl bg-base-100 border border-base-content/10 shadow-lg shadow-black/5",
      @class
    ]}>
      <div class="flex items-center gap-2 mb-4">
        <.icon name={@icon} class="w-5 h-5 text-base-content/40" />
        <h2 class="text-lg font-semibold text-base-content">{@title}</h2>
        <%= if @count do %>
          <span class="px-2 py-0.5 rounded-full text-xs font-bold bg-base-content/10 text-base-content/60">
            {@count}
          </span>
        <% end %>
      </div>
      {render_slot(@inner_block)}
    </section>
    """
  end

  attr :status, :atom, required: true

  defp status_badge(assigns) do
    {bg, text, icon} = status_style(assigns.status)
    assigns = assign(assigns, bg: bg, text: text, icon: icon)

    ~H"""
    <span class={[
      "inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-sm font-semibold",
      @bg,
      @text
    ]}>
      <.icon name={@icon} class="w-4 h-4" />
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

  defp format_level(:five_min), do: "5-Minute"
  defp format_level(:hourly), do: "Hourly"
  defp format_level(:daily), do: "Daily"

  defp level_icon(:five_min), do: "hero-bolt"
  defp level_icon(:hourly), do: "hero-clock"
  defp level_icon(:daily), do: "hero-calendar"

  defp level_icon_bg(:five_min), do: "bg-warning/10 border-warning/20 text-warning"
  defp level_icon_bg(:hourly), do: "bg-info/10 border-info/20 text-info"
  defp level_icon_bg(:daily), do: "bg-primary/10 border-primary/20 text-primary"

  defp format_time_range(start_time, end_time) do
    start_str = Calendar.strftime(start_time, "%b %d, %Y %H:%M")
    end_str = Calendar.strftime(end_time, "%H:%M")
    "#{start_str} - #{end_str}"
  end

  defp humanize_key(key) when is_binary(key) do
    key
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp format_metadata_value(value) when is_map(value) do
    JSON.encode!(value)
  end

  defp format_metadata_value(value) when is_list(value) do
    Enum.join(value, ", ")
  end

  defp format_metadata_value(value) when is_number(value) do
    if is_float(value) do
      :erlang.float_to_binary(value, decimals: 1)
    else
      to_string(value)
    end
  end

  defp format_metadata_value(value), do: to_string(value)

  defp render_markdown(markdown) when is_binary(markdown) do
    markdown
    |> MDEx.to_html!(
      extension: [table: true, strikethrough: true, autolink: true, tasklist: true]
    )
    |> Phoenix.HTML.raw()
  end

  defp render_markdown(_), do: ""
end
