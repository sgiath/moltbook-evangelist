defmodule NostrBot.Evangelist.Workers.EvangelistWorker do
  @moduledoc """
  Oban worker that generates and posts content for a single evangelist agent.

  Handles:
  1. Validating the agent is active and account is claimed
  2. Loading context (summaries, doc content)
  3. Calling the generator
  4. Posting to MoltBook
  5. Recording memories
  """
  use Oban.Worker, queue: :news_digest, max_attempts: 1

  require Logger

  alias NostrBot.Evangelist
  alias NostrBot.Evangelist.Generator
  alias NostrBot.Moltbook.Posts
  alias NostrBot.Moltbook.Comments
  alias NostrBot.NewsDigest

  @doc_path "docs/nostr_vs_centralized_services.md"

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"agent_id" => agent_id}}) do
    agent = Evangelist.get_agent!(agent_id)

    with :ok <- validate_agent(agent),
         :ok <- validate_account(agent.account) do
      run_cycle(agent)
    end
  end

  @impl Oban.Worker
  def timeout(_job), do: :timer.minutes(5)

  defp validate_agent(agent) do
    if agent.active do
      :ok
    else
      Logger.info("Evangelist agent #{agent.id} is inactive, skipping")
      :ok
    end
  end

  defp validate_account(account) do
    if account.status == :claimed do
      :ok
    else
      Logger.info("Account #{account.name} is not claimed, skipping")
      :ok
    end
  end

  defp run_cycle(agent) do
    Logger.info("Running evangelist cycle for #{agent.account.name}")

    context = load_context()

    case Generator.generate(agent, context) do
      {:ok, %{post: post, comment: comment}} ->
        execute_post(agent, post)
        execute_comment(agent, comment)
        :ok

      {:error, reason} ->
        Logger.error("Generator failed for agent #{agent.id}: #{inspect(reason)}")
        :ok
    end
  end

  defp load_context do
    summaries = NewsDigest.recent_hourly_summaries(3)
    doc_content = load_doc_content()

    %{
      summaries: summaries,
      doc_content: doc_content
    }
  end

  defp load_doc_content do
    case File.read(@doc_path) do
      {:ok, content} -> content
      {:error, _} -> nil
    end
  end

  defp execute_post(_agent, nil) do
    Logger.warning("Generator returned nil post, skipping")
  end

  defp execute_post(agent, post) do
    params = %{
      submolt: post.submolt,
      title: post.title,
      content: post.content
    }

    case Posts.create(agent.account, params) do
      {:ok, result} ->
        Logger.info("Posted to #{post.submolt}: #{post.title}")

        Evangelist.create_memory(%{
          agent_id: agent.id,
          type: :post,
          moltbook_id: get_in(result, ["post", "id"]),
          submolt: post.submolt,
          argument_key: post.argument_key,
          content_summary: truncate(post.title <> ": " <> post.content, 200)
        })

      {:error, reason} ->
        Logger.error("Failed to post: #{inspect(reason)}")
    end
  end

  defp execute_comment(_agent, nil) do
    Logger.warning("Generator returned nil comment, skipping")
  end

  defp execute_comment(agent, comment) do
    case Comments.create(agent.account, comment.post_id, %{content: comment.content}) do
      {:ok, result} ->
        Logger.info("Commented on post #{comment.post_id}")

        Evangelist.create_memory(%{
          agent_id: agent.id,
          type: :comment,
          moltbook_id: get_in(result, ["comment", "id"]),
          target_post_id: comment.post_id,
          argument_key: comment.argument_key,
          content_summary: truncate(comment.content, 200)
        })

      {:error, reason} ->
        Logger.error("Failed to comment: #{inspect(reason)}")
    end
  end

  defp truncate(str, max) when byte_size(str) <= max, do: str
  defp truncate(str, max), do: String.slice(str, 0, max) <> "..."
end
