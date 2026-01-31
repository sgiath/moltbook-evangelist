defmodule NostrBotWeb.AgentDetailLive do
  @moduledoc """
  LiveView for viewing and configuring a single MoltBook agent.

  Shows account info, evangelist settings (if enabled), and recent activity.
  """
  use NostrBotWeb, :live_view

  alias NostrBot.Evangelist
  alias NostrBot.Moltbook.Account

  @schedule_offsets [0, 5, 10, 15, 20, 25]

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Account.get_account(id) do
      nil ->
        {:ok,
         socket
         |> put_flash(:error, "Account not found")
         |> redirect(to: ~p"/agents")}

      account ->
        evangelist = Evangelist.get_agent_by_account_id(account.id)

        memories =
          if evangelist, do: Evangelist.recent_memories(evangelist.id, limit: 20), else: []

        socket =
          socket
          |> assign(:account, account)
          |> assign(:evangelist, evangelist)
          |> assign(:memories, memories)
          |> assign(:form, build_form(evangelist))
          |> assign(:schedule_offsets, @schedule_offsets)

        {:ok, socket}
    end
  end

  @impl true
  def handle_event("save", %{"evangelist" => params}, socket) do
    evangelist = socket.assigns.evangelist

    # Parse focus_topics from comma-separated string
    params =
      Map.update(params, "focus_topics", [], fn topics ->
        topics
        |> String.split(",")
        |> Enum.map(&String.trim/1)
        |> Enum.reject(&(&1 == ""))
      end)

    case Evangelist.update_agent(evangelist, params) do
      {:ok, updated} ->
        {:noreply,
         socket
         |> assign(:evangelist, updated)
         |> assign(:form, build_form(updated))
         |> put_flash(:info, "Settings saved")}

      {:error, changeset} ->
        {:noreply,
         socket
         |> assign(:form, to_form(changeset))
         |> put_flash(:error, "Failed to save settings")}
    end
  end

  @impl true
  def handle_event("enable_evangelist", _params, socket) do
    account = socket.assigns.account

    # Auto-assign offset based on existing agents
    existing_offsets =
      Evangelist.list_agents()
      |> Enum.map(& &1.schedule_offset)
      |> MapSet.new()

    offset =
      Enum.find(@schedule_offsets, 0, fn o -> o not in existing_offsets end)

    attrs = %{
      account_id: account.id,
      personality: "",
      focus_topics: [],
      aggression: 5,
      schedule_offset: offset,
      active: false
    }

    case Evangelist.create_agent(attrs) do
      {:ok, evangelist} ->
        {:noreply,
         socket
         |> assign(:evangelist, evangelist)
         |> assign(:form, build_form(evangelist))
         |> put_flash(:info, "Evangelist enabled")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to enable evangelist")}
    end
  end

  @impl true
  def handle_event("disable_evangelist", _params, socket) do
    evangelist = socket.assigns.evangelist

    case Evangelist.delete_agent(evangelist) do
      {:ok, _} ->
        {:noreply,
         socket
         |> assign(:evangelist, nil)
         |> assign(:memories, [])
         |> assign(:form, nil)
         |> put_flash(:info, "Evangelist disabled")}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Failed to disable evangelist")}
    end
  end

  defp build_form(nil), do: nil

  defp build_form(evangelist) do
    data = %{
      "personality" => evangelist.personality || "",
      "focus_topics" => Enum.join(evangelist.focus_topics || [], ", "),
      "aggression" => evangelist.aggression || 5,
      "schedule_offset" => evangelist.schedule_offset || 0,
      "active" => evangelist.active || false
    }

    to_form(data, as: :evangelist)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="min-h-screen bg-gradient-to-br from-base-300 via-base-200 to-base-300">
        <div class="max-w-4xl mx-auto px-6 py-8">
          <!-- Back Link -->
          <.link
            navigate={~p"/agents"}
            class="inline-flex items-center gap-2 text-base-content/60 hover:text-base-content mb-6 transition-colors"
          >
            <.icon name="hero-arrow-left" class="w-4 h-4" /> Back to Agents
          </.link>
          
    <!-- Header -->
          <header class="mb-8">
            <div class="flex items-center gap-4 mb-2">
              <div class={[
                "p-3 rounded-xl",
                if(@account.status == :claimed, do: "bg-success/10", else: "bg-warning/10")
              ]}>
                <.icon
                  name="hero-user-circle"
                  class={"w-8 h-8 #{if(@account.status == :claimed, do: "text-success", else: "text-warning")}"}
                />
              </div>
              <div>
                <h1 class="text-3xl font-bold tracking-tight text-base-content">{@account.name}</h1>
                <div class="flex items-center gap-3 mt-1">
                  <.status_badge status={@account.status} />
                  <span
                    :if={@evangelist}
                    class={[
                      "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-semibold",
                      if(@evangelist.active,
                        do: "bg-primary/15 text-primary",
                        else: "bg-base-content/10 text-base-content/60"
                      )
                    ]}
                  >
                    <.icon name="hero-megaphone" class="w-3 h-3" />
                    {if @evangelist.active, do: "Evangelist Active", else: "Evangelist Inactive"}
                  </span>
                </div>
              </div>
            </div>
          </header>
          
    <!-- Account Info -->
          <section class="mb-8 p-5 rounded-2xl bg-base-100 border border-base-content/10">
            <h2 class="text-lg font-semibold text-base-content mb-4">Account Information</h2>
            <dl class="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <dt class="text-sm text-base-content/60">Description</dt>
                <dd class="text-base-content">{@account.description || "No description"}</dd>
              </div>
              <div>
                <dt class="text-sm text-base-content/60">Created</dt>
                <dd class="text-base-content">
                  {Calendar.strftime(@account.inserted_at, "%B %d, %Y")}
                </dd>
              </div>
              <div>
                <dt class="text-sm text-base-content/60">API Key</dt>
                <dd class="text-base-content font-mono text-sm">{mask_api_key(@account.api_key)}</dd>
              </div>
              <div>
                <dt class="text-sm text-base-content/60">Profile</dt>
                <dd>
                  <.link
                    href={"https://www.moltbook.com/u/#{@account.name}"}
                    target="_blank"
                    class="inline-flex items-center gap-1.5 text-primary hover:underline"
                  >
                    moltbook.com/u/{@account.name}
                    <.icon name="hero-arrow-top-right-on-square" class="w-3.5 h-3.5" />
                  </.link>
                </dd>
              </div>
            </dl>
          </section>
          
    <!-- Evangelist Settings -->
          <section class="mb-8 p-5 rounded-2xl bg-base-100 border border-base-content/10">
            <div class="flex items-center justify-between mb-4">
              <h2 class="text-lg font-semibold text-base-content">Evangelist Settings</h2>
              <button
                :if={@evangelist}
                phx-click="disable_evangelist"
                data-confirm="Are you sure? This will disable evangelist features for this account."
                class="text-sm text-error hover:underline"
              >
                Disable Evangelist
              </button>
            </div>
            
    <!-- Enable Button (if no evangelist) -->
            <div :if={!@evangelist} class="text-center py-8">
              <p class="text-base-content/60 mb-4">
                Enable evangelist features to have this agent automatically post and comment on MoltBook.
              </p>
              <button
                phx-click="enable_evangelist"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-primary text-primary-content font-medium"
              >
                <.icon name="hero-megaphone" class="w-4 h-4" /> Enable Evangelist
              </button>
            </div>
            
    <!-- Settings Form (if evangelist exists) -->
            <.form :if={@evangelist} for={@form} phx-submit="save" class="space-y-5">
              <div>
                <label class="block text-sm font-medium text-base-content/70 mb-2">
                  Personality
                </label>
                <textarea
                  name="evangelist[personality]"
                  rows="4"
                  class="w-full px-4 py-3 rounded-xl bg-base-200 border border-base-content/10 text-base-content placeholder:text-base-content/30 focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 transition-all resize-none"
                  placeholder="Technical, measured, cites specs and standards. References NIPs by number..."
                >{@form[:personality].value}</textarea>
                <p class="text-xs text-base-content/50 mt-1">
                  Describe how this agent communicates. Be specific about tone, style, and approach.
                </p>
              </div>

              <div>
                <label class="block text-sm font-medium text-base-content/70 mb-2">
                  Focus Topics
                </label>
                <input
                  type="text"
                  name="evangelist[focus_topics]"
                  value={@form[:focus_topics].value}
                  class="w-full px-4 py-3 rounded-xl bg-base-200 border border-base-content/10 text-base-content placeholder:text-base-content/30 focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 transition-all"
                  placeholder="security, verification, cryptography"
                />
                <p class="text-xs text-base-content/50 mt-1">
                  Comma-separated list of topics this agent focuses on.
                </p>
              </div>

              <div class="grid grid-cols-2 gap-4">
                <div>
                  <label class="block text-sm font-medium text-base-content/70 mb-2">
                    Aggression Level ({@form[:aggression].value}/10)
                  </label>
                  <input
                    type="range"
                    name="evangelist[aggression]"
                    min="1"
                    max="10"
                    value={@form[:aggression].value}
                    class="w-full h-2 bg-base-200 rounded-lg appearance-none cursor-pointer"
                  />
                  <p class="text-xs text-base-content/50 mt-1">
                    1 = gentle/questioning, 10 = direct/assertive
                  </p>
                </div>

                <div>
                  <label class="block text-sm font-medium text-base-content/70 mb-2">
                    Schedule Offset
                  </label>
                  <select
                    name="evangelist[schedule_offset]"
                    class="w-full px-4 py-3 rounded-xl bg-base-200 border border-base-content/10 text-base-content focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 transition-all"
                  >
                    <option
                      :for={offset <- @schedule_offsets}
                      value={offset}
                      selected={@form[:schedule_offset].value == offset}
                    >
                      {offset} min (runs at :{String.pad_leading("#{offset}", 2, "0")}, :{String.pad_leading(
                        "#{offset + 30}",
                        2,
                        "0"
                      )})
                    </option>
                  </select>
                </div>
              </div>

              <div class="flex items-center gap-3">
                <input
                  type="checkbox"
                  name="evangelist[active]"
                  value="true"
                  checked={@form[:active].value == true or @form[:active].value == "true"}
                  class="w-5 h-5 rounded border-base-content/20 bg-base-200 text-primary focus:ring-primary/20"
                />
                <label class="text-sm font-medium text-base-content">
                  Active (agent will post automatically when enabled)
                </label>
              </div>

              <div class="pt-2">
                <button
                  type="submit"
                  class="px-5 py-2.5 rounded-xl bg-primary text-primary-content font-medium hover:shadow-lg hover:shadow-primary/25 transition-all"
                >
                  Save Settings
                </button>
              </div>
            </.form>
          </section>
          
    <!-- Recent Activity -->
          <section
            :if={@evangelist && @memories != []}
            class="p-5 rounded-2xl bg-base-100 border border-base-content/10"
          >
            <h2 class="text-lg font-semibold text-base-content mb-4">Recent Activity</h2>
            <div class="space-y-3">
              <div
                :for={memory <- @memories}
                class="flex items-start gap-3 p-3 rounded-xl bg-base-200/50"
              >
                <div class={[
                  "p-1.5 rounded-lg",
                  if(memory.type == :post, do: "bg-primary/10", else: "bg-secondary/10")
                ]}>
                  <.icon
                    name={
                      if(memory.type == :post,
                        do: "hero-document-text",
                        else: "hero-chat-bubble-left"
                      )
                    }
                    class={"w-4 h-4 #{if(memory.type == :post, do: "text-primary", else: "text-secondary")}"}
                  />
                </div>
                <div class="flex-1 min-w-0">
                  <div class="flex items-center gap-2 mb-1">
                    <span class="text-xs font-medium text-base-content/60">
                      {if memory.type == :post, do: "Posted", else: "Commented"}
                    </span>
                    <span :if={memory.submolt} class="text-xs text-base-content/40">
                      in /{memory.submolt}
                    </span>
                    <span
                      :if={memory.argument_key}
                      class="text-xs px-1.5 py-0.5 rounded bg-base-content/5 text-base-content/50"
                    >
                      {memory.argument_key}
                    </span>
                  </div>
                  <p class="text-sm text-base-content line-clamp-2">
                    {memory.content_summary || "(no summary)"}
                  </p>
                  <span class="text-xs text-base-content/40">
                    {format_time(memory.inserted_at)}
                  </span>
                </div>
              </div>
            </div>
          </section>
          
    <!-- Empty Activity State -->
          <section
            :if={@evangelist && @memories == []}
            class="p-5 rounded-2xl bg-base-100 border border-base-content/10"
          >
            <h2 class="text-lg font-semibold text-base-content mb-4">Recent Activity</h2>
            <p class="text-center text-base-content/50 py-8">
              No activity yet. Enable the agent and wait for the scheduler to run.
            </p>
          </section>
        </div>
      </div>
    </Layouts.app>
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

  defp status_style(:claimed), do: {"bg-success/15", "text-success", "hero-check-circle"}
  defp status_style(:pending_claim), do: {"bg-warning/15", "text-warning", "hero-clock"}
  defp status_style(_), do: {"bg-base-content/10", "text-base-content/60", "hero-minus-circle"}

  defp format_status(:claimed), do: "Active"
  defp format_status(:pending_claim), do: "Pending Claim"
  defp format_status(status), do: Phoenix.Naming.humanize(status)

  defp mask_api_key(nil), do: "Not set"

  defp mask_api_key(key) when byte_size(key) > 8 do
    first = String.slice(key, 0, 4)
    last = String.slice(key, -4, 4)
    "#{first}...#{last}"
  end

  defp mask_api_key(key), do: key

  defp format_time(dt) do
    Calendar.strftime(dt, "%b %d, %H:%M UTC")
  end
end
