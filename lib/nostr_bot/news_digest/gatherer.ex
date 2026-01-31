defmodule NostrBot.NewsDigest.Gatherer do
  @moduledoc """
  Data gathering module for MoltBook activity.

  Fetches posts, submolts, and other data from the MoltBook API.
  Handles API failures gracefully without crashing.
  """

  require Logger

  alias NostrBot.Moltbook.Account
  alias NostrBot.Moltbook.Posts
  alias NostrBot.Moltbook.Submolts

  @doc """
  Gathers MoltBook activity data for analysis.

  Fetches:
  - Latest posts (sort: new) - filtered to `since` timestamp if provided
  - Hot posts (sort: hot) - unfiltered (current platform state)
  - Rising posts (sort: rising) - unfiltered (current platform state)
  - List of submolts with subscriber counts

  ## Options

    * `:since` - DateTime to filter "new" posts by created_at (optional)

  Returns `{:ok, raw_data}` where raw_data is a map with keys for each data type,
  or `{:error, reason}` if all requests fail.
  """
  @spec gather(Account.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def gather(%Account{} = account, opts \\ []) do
    since = Keyword.get(opts, :since)

    results = %{
      new_posts: fetch_posts(account, :new, since),
      hot_posts: fetch_posts(account, :hot, nil),
      rising_posts: fetch_posts(account, :rising, nil),
      submolts: fetch_submolts(account)
    }

    # Check if we got any data at all
    successful_results =
      results
      |> Enum.filter(fn {_key, result} -> match?({:ok, _}, result) end)
      |> Enum.into(%{}, fn {key, {:ok, data}} -> {key, data} end)

    if map_size(successful_results) == 0 do
      Logger.error("All MoltBook API requests failed")
      {:error, :all_requests_failed}
    else
      # Log any failures
      results
      |> Enum.filter(fn {_key, result} -> match?({:error, _}, result) end)
      |> Enum.each(fn {key, {:error, reason}} ->
        Logger.warning("Failed to fetch #{key}: #{inspect(reason)}")
      end)

      {:ok, successful_results}
    end
  end

  defp fetch_posts(account, sort, since) do
    case Posts.list(account, sort: sort, limit: 25) do
      {:ok, %{"posts" => posts}} ->
        process_posts(posts, sort, since)

      {:ok, posts} when is_list(posts) ->
        process_posts(posts, sort, since)

      {:error, reason} ->
        Logger.warning("Failed to fetch #{sort} posts: #{inspect(reason)}")
        {:error, reason}
    end
  rescue
    e ->
      Logger.error("Exception fetching #{sort} posts: #{Exception.message(e)}")
      {:error, {:exception, e}}
  end

  # For "new" posts with a since timestamp, filter and return stats
  defp process_posts(posts, :new, %DateTime{} = since) do
    fetched = length(posts)
    filtered = filter_posts_by_time(posts, since)
    in_window = length(filtered)
    all_in_window = fetched > 0 and fetched == in_window

    {:ok, {filtered, %{fetched: fetched, in_window: in_window, all_in_window: all_in_window}}}
  end

  # For hot/rising or when no since provided, return posts as-is
  defp process_posts(posts, _sort, _since) do
    {:ok, posts}
  end

  defp filter_posts_by_time(posts, since) do
    Enum.filter(posts, fn post ->
      case parse_created_at(post["created_at"]) do
        {:ok, created_at} ->
          DateTime.compare(created_at, since) != :lt

        :error ->
          Logger.warning("Skipping post with invalid created_at: #{inspect(post["id"])}")
          false
      end
    end)
  end

  defp parse_created_at(nil), do: :error

  defp parse_created_at(timestamp) when is_binary(timestamp) do
    case DateTime.from_iso8601(timestamp) do
      {:ok, dt, _offset} -> {:ok, dt}
      {:error, _} -> :error
    end
  end

  defp parse_created_at(_), do: :error

  defp fetch_submolts(account) do
    case Submolts.list(account) do
      {:ok, %{"submolts" => submolts}} ->
        {:ok, submolts}

      {:ok, submolts} when is_list(submolts) ->
        {:ok, submolts}

      {:error, reason} ->
        Logger.warning("Failed to fetch submolts: #{inspect(reason)}")
        {:error, reason}
    end
  rescue
    e ->
      Logger.error("Exception fetching submolts: #{Exception.message(e)}")
      {:error, {:exception, e}}
  end
end
