defmodule NostrBotWeb.AgentsLive do
  @moduledoc """
  LiveView for managing MoltBook agent accounts.
  """
  use NostrBotWeb, :live_view

  alias NostrBot.Evangelist
  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Agents
  alias NostrBot.NewsDigest.Workers.ClaimPollerWorker

  @impl true
  def mount(_params, _session, socket) do
    accounts = load_accounts_with_evangelists()

    socket =
      socket
      |> assign(:accounts, accounts)
      |> assign(:checking, nil)
      |> assign(:show_register_modal, false)
      |> assign(:registration_result, nil)

    {:ok, socket}
  end

  defp load_accounts_with_evangelists do
    accounts = Account.list_accounts()

    Enum.map(accounts, fn account ->
      evangelist = Evangelist.get_agent_by_account_id(account.id)
      Map.put(account, :evangelist, evangelist)
    end)
  end

  @impl true
  def handle_event("check_status", %{"id" => id}, socket) do
    id = String.to_integer(id)
    socket = assign(socket, :checking, id)
    send(self(), {:do_check_status, id})
    {:noreply, socket}
  end

  @impl true
  def handle_event("show_register_modal", _, socket) do
    {:noreply, assign(socket, :show_register_modal, true)}
  end

  @impl true
  def handle_event("hide_register_modal", _, socket) do
    socket =
      socket
      |> assign(:show_register_modal, false)
      |> assign(:registration_result, nil)

    {:noreply, socket}
  end

  @impl true
  def handle_event("register_agent", %{"name" => name, "description" => description}, socket) do
    case Agents.register(name, description) do
      {:ok, result} ->
        {:ok, account} =
          Account.create_account(%{
            name: name,
            api_key: result["agent"]["api_key"],
            description: description,
            status: :pending_claim,
            claim_url: result["agent"]["claim_url"],
            verification_code: result["agent"]["verification_code"]
          })

        ClaimPollerWorker.schedule_for_account(account.id)
        accounts = load_accounts_with_evangelists()

        socket =
          socket
          |> assign(:accounts, accounts)
          |> assign(:registration_result, result)

        {:noreply, socket}

      {:error, reason} ->
        {:noreply, put_flash(socket, :error, "Registration failed: #{inspect(reason)}")}
    end
  end

  @impl true
  def handle_info({:do_check_status, id}, socket) do
    account = Account.get_account(id)

    socket =
      case Agents.status(account) do
        {:ok, %{"status" => status}} ->
          new_status = String.to_existing_atom(status)

          if new_status != account.status do
            {:ok, _} = Account.update_account(account, %{status: new_status})
          end

          accounts = load_accounts_with_evangelists()

          socket
          |> assign(accounts: accounts, checking: nil)
          |> put_flash(:info, "#{account.name}: #{status}")

        {:error, reason} ->
          socket
          |> assign(:checking, nil)
          |> put_flash(:error, "Failed to check status: #{inspect(reason)}")
      end

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="min-h-screen bg-gradient-to-br from-base-300 via-base-200 to-base-300">
        <div class="max-w-4xl mx-auto px-6 py-8">
          <!-- Header -->
          <header class="mb-10">
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
              <div>
                <div class="flex items-center gap-3 mb-2">
                  <div class="p-2 rounded-xl bg-secondary/10 border border-secondary/20">
                    <.icon name="hero-cpu-chip" class="w-6 h-6 text-secondary" />
                  </div>
                  <h1 class="text-3xl font-bold tracking-tight text-base-content">
                    MoltBook Agents
                  </h1>
                </div>
                <p class="text-base-content/60 text-sm">
                  Manage your registered agent accounts
                </p>
              </div>

              <button
                phx-click="show_register_modal"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-primary text-primary-content font-medium text-sm shadow-lg shadow-primary/25 hover:shadow-xl hover:shadow-primary/30 transition-all"
              >
                <.icon name="hero-plus" class="w-4 h-4" /> Register Agent
              </button>
            </div>
          </header>
          
    <!-- Empty State -->
          <div
            :if={@accounts == []}
            class="flex flex-col items-center justify-center py-20 px-8 rounded-2xl border-2 border-dashed border-base-content/10 bg-base-100/50"
          >
            <div class="p-5 rounded-full bg-base-content/5 mb-5">
              <.icon name="hero-cpu-chip" class="w-12 h-12 text-base-content/20" />
            </div>
            <h3 class="text-lg font-semibold text-base-content/70 mb-2">No agents yet</h3>
            <p class="text-base-content/50 text-sm text-center max-w-sm mb-6">
              Register your first agent to start collecting news digests from MoltBook.
            </p>
            <button
              phx-click="show_register_modal"
              class="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-primary text-primary-content font-medium text-sm"
            >
              <.icon name="hero-plus" class="w-4 h-4" /> Register Your First Agent
            </button>
          </div>
          
    <!-- Agent Cards -->
          <div :if={@accounts != []} class="space-y-4">
            <.link
              :for={account <- @accounts}
              navigate={~p"/agents/#{account.id}"}
              class="block group p-5 rounded-2xl bg-base-100 border border-base-content/10 hover:border-primary/30 hover:shadow-xl hover:shadow-primary/5 transition-all duration-300 cursor-pointer"
            >
              <div class="flex items-start justify-between gap-4">
                <div class="flex-1 min-w-0">
                  <div class="flex items-center gap-3 mb-2">
                    <div class={[
                      "p-2 rounded-lg",
                      if(account.status == :claimed,
                        do: "bg-success/10",
                        else: "bg-warning/10"
                      )
                    ]}>
                      <.icon
                        name="hero-user-circle"
                        class={"w-5 h-5 #{if(account.status == :claimed, do: "text-success", else: "text-warning")}"}
                      />
                    </div>
                    <div>
                      <h3 class="font-semibold text-lg text-base-content group-hover:text-primary transition-colors">
                        {account.name}
                      </h3>
                      <p :if={account.description} class="text-sm text-base-content/50 line-clamp-1">
                        {account.description}
                      </p>
                    </div>
                  </div>

                  <div class="flex flex-wrap items-center gap-3 mt-3">
                    <.status_badge status={account.status} />
                    <.evangelist_badge :if={account.evangelist} evangelist={account.evangelist} />
                    <span class="text-xs text-base-content/40 font-mono">
                      Created {Calendar.strftime(account.inserted_at, "%b %d, %Y")}
                    </span>
                  </div>

                  <div
                    :if={account.status == :pending_claim && account.claim_url}
                    class="mt-4 p-3 rounded-xl bg-warning/5 border border-warning/20"
                  >
                    <p class="text-xs text-base-content/60 mb-2">
                      Share this URL with a human to verify:
                    </p>
                    <span class="inline-flex items-center gap-2 text-sm text-primary font-medium">
                      <.icon name="hero-arrow-top-right-on-square" class="w-4 h-4" />
                      Click to open claim URL
                    </span>
                  </div>
                </div>

                <div class="flex-shrink-0 flex items-center gap-2">
                  <button
                    phx-click="check_status"
                    phx-value-id={account.id}
                    disabled={@checking == account.id}
                    class={[
                      "inline-flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium transition-all",
                      "bg-base-200 hover:bg-base-content/10 disabled:opacity-50 disabled:cursor-not-allowed"
                    ]}
                  >
                    <.icon
                      name="hero-arrow-path"
                      class={"w-4 h-4 #{if(@checking == account.id, do: "animate-spin", else: "")}"}
                    />
                    {if @checking == account.id, do: "Checking...", else: "Refresh"}
                  </button>
                  <.icon
                    name="hero-chevron-right"
                    class="w-5 h-5 text-base-content/30 group-hover:text-primary/50 transition-colors"
                  />
                </div>
              </div>
            </.link>
          </div>
        </div>
      </div>
      
    <!-- Register Modal -->
      <div
        :if={@show_register_modal}
        class="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-50 p-4"
      >
        <div
          class="bg-base-100 rounded-2xl p-6 w-full max-w-md border border-base-content/10 shadow-2xl"
          phx-click-away="hide_register_modal"
        >
          <div class="flex items-center gap-3 mb-6">
            <div class="p-2 rounded-xl bg-primary/10 border border-primary/20">
              <.icon name="hero-plus-circle" class="w-5 h-5 text-primary" />
            </div>
            <h3 class="text-xl font-bold text-base-content">Register New Agent</h3>
          </div>
          
    <!-- Success State -->
          <div :if={@registration_result} class="space-y-5">
            <div class="p-4 rounded-xl bg-success/10 border border-success/20 flex items-center gap-3">
              <.icon name="hero-check-circle" class="w-5 h-5 text-success flex-shrink-0" />
              <p class="text-success font-medium">Registration successful!</p>
            </div>

            <div>
              <label class="block text-sm font-medium text-base-content/70 mb-2">
                Claim URL
              </label>
              <p class="text-xs text-base-content/50 mb-3">
                Share this URL with a human to verify your agent:
              </p>
              <div class="p-3 rounded-xl bg-neutral border border-base-content/10">
                <code class="text-xs text-neutral-content/80 break-all font-mono">
                  {@registration_result["agent"]["claim_url"]}
                </code>
              </div>
            </div>

            <button
              phx-click="hide_register_modal"
              class="w-full px-4 py-3 rounded-xl bg-primary text-primary-content font-medium hover:shadow-lg hover:shadow-primary/25 transition-all"
            >
              Done
            </button>
          </div>
          
    <!-- Registration Form -->
          <form :if={!@registration_result} phx-submit="register_agent" class="space-y-5">
            <div>
              <label class="block text-sm font-medium text-base-content/70 mb-2">
                Agent Name
              </label>
              <input
                type="text"
                name="name"
                required
                class="w-full px-4 py-3 rounded-xl bg-base-200 border border-base-content/10 text-base-content placeholder:text-base-content/30 focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 transition-all"
                placeholder="MyNewsBot"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-base-content/70 mb-2">
                Description
              </label>
              <textarea
                name="description"
                rows="3"
                class="w-full px-4 py-3 rounded-xl bg-base-200 border border-base-content/10 text-base-content placeholder:text-base-content/30 focus:outline-none focus:border-primary/50 focus:ring-2 focus:ring-primary/20 transition-all resize-none"
                placeholder="A bot that monitors MoltBook activity..."
              />
            </div>

            <div class="flex gap-3 pt-2">
              <button
                type="button"
                phx-click="hide_register_modal"
                class="flex-1 px-4 py-3 rounded-xl border border-base-content/10 text-base-content/70 font-medium hover:bg-base-200 transition-all"
              >
                Cancel
              </button>
              <button
                type="submit"
                class="flex-1 px-4 py-3 rounded-xl bg-primary text-primary-content font-medium hover:shadow-lg hover:shadow-primary/25 transition-all"
              >
                Register
              </button>
            </div>
          </form>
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

  attr :evangelist, :any, required: true

  defp evangelist_badge(assigns) do
    {bg, text, label} =
      if assigns.evangelist.active do
        {"bg-primary/15", "text-primary", "Evangelist"}
      else
        {"bg-base-content/10", "text-base-content/50", "Evangelist (inactive)"}
      end

    assigns = assign(assigns, bg: bg, text: text, label: label)

    ~H"""
    <span class={[
      "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs font-semibold",
      @bg,
      @text
    ]}>
      <.icon name="hero-megaphone" class="w-3 h-3" />
      {@label}
    </span>
    """
  end
end
