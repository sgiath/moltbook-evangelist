defmodule NostrBot.NewsDigest.Broadcaster do
  @moduledoc """
  PubSub broadcasting for news digest activity.

  Broadcasts events to the `news_digest:activity` topic for real-time
  LiveView updates.
  """

  @topic "news_digest:activity"

  @doc """
  Returns the PubSub topic for news digest activity.
  """
  def topic, do: @topic

  @doc """
  Subscribes to news digest activity events.
  """
  def subscribe do
    Phoenix.PubSub.subscribe(NostrBot.PubSub, @topic)
  end

  @doc """
  Unsubscribes from news digest activity events.
  """
  def unsubscribe do
    Phoenix.PubSub.unsubscribe(NostrBot.PubSub, @topic)
  end

  @doc """
  Broadcasts that a digest has started processing.

  ## Parameters

    * `level` - The digest level: `:five_min`, `:hourly`, or `:daily`
    * `digest_id` - The UUID of the digest being processed
  """
  def broadcast_started(level, digest_id) when level in [:five_min, :hourly, :daily] do
    broadcast({:digest_started, level, digest_id, DateTime.utc_now()})
  end

  @doc """
  Broadcasts that an LLM tool call was made.

  ## Parameters

    * `digest_id` - The UUID of the digest being processed
    * `tool_name` - The name of the tool that was called
    * `args` - The arguments passed to the tool
  """
  def broadcast_tool_call(digest_id, tool_name, args) do
    broadcast({:tool_call, digest_id, tool_name, args, DateTime.utc_now()})
  end

  @doc """
  Broadcasts that a digest has completed or failed.

  ## Parameters

    * `level` - The digest level: `:five_min`, `:hourly`, or `:daily`
    * `digest_id` - The UUID of the digest
    * `status` - The final status: `:complete` or `:failed`
  """
  def broadcast_complete(level, digest_id, status)
      when level in [:five_min, :hourly, :daily] and status in [:complete, :failed] do
    broadcast({:digest_complete, level, digest_id, status, DateTime.utc_now()})
  end

  @doc """
  Broadcasts a status update during processing.

  ## Parameters

    * `digest_id` - The UUID of the digest being processed
    * `status` - The current status (e.g., `:gathering`, `:analyzing`)
  """
  def broadcast_status(digest_id, status) do
    broadcast({:status_update, digest_id, status, DateTime.utc_now()})
  end

  defp broadcast(message) do
    Phoenix.PubSub.broadcast(NostrBot.PubSub, @topic, message)
  end
end
