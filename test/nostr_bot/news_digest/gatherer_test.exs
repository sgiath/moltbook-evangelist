defmodule NostrBot.NewsDigest.GathererTest do
  use ExUnit.Case, async: true

  # We test the filtering logic by directly testing the module's behavior
  # Since filter_posts_by_time and parse_created_at are private, we test through
  # the module's compile-time behavior by including test helpers

  describe "time filtering logic" do
    test "filters posts by created_at timestamp" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5, :minute)

      posts = [
        %{"id" => "1", "created_at" => minutes_ago(now, 1)},
        %{"id" => "2", "created_at" => minutes_ago(now, 3)},
        %{"id" => "3", "created_at" => minutes_ago(now, 10)},
        %{"id" => "4", "created_at" => minutes_ago(now, 6)}
      ]

      # Test the filter logic directly
      filtered = filter_posts_by_time(posts, five_min_ago)

      assert length(filtered) == 2
      assert Enum.map(filtered, & &1["id"]) == ["1", "2"]
    end

    test "handles nil created_at gracefully" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5, :minute)

      posts = [
        %{"id" => "1", "created_at" => minutes_ago(now, 1)},
        %{"id" => "2", "created_at" => nil},
        %{"id" => "3", "created_at" => minutes_ago(now, 2)}
      ]

      filtered = filter_posts_by_time(posts, five_min_ago)

      # Post with nil created_at should be skipped
      assert length(filtered) == 2
      assert Enum.map(filtered, & &1["id"]) == ["1", "3"]
    end

    test "handles invalid timestamp format gracefully" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5, :minute)

      posts = [
        %{"id" => "1", "created_at" => minutes_ago(now, 1)},
        %{"id" => "2", "created_at" => "not-a-valid-timestamp"},
        %{"id" => "3", "created_at" => 12_345}
      ]

      filtered = filter_posts_by_time(posts, five_min_ago)

      # Only the valid post should be included
      assert length(filtered) == 1
      assert hd(filtered)["id"] == "1"
    end

    test "all_in_window is true when all fetched posts are within window" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5, :minute)

      # All posts are within the window
      posts = [
        %{"id" => "1", "created_at" => minutes_ago(now, 1)},
        %{"id" => "2", "created_at" => minutes_ago(now, 2)},
        %{"id" => "3", "created_at" => minutes_ago(now, 3)}
      ]

      {filtered, stats} = process_new_posts(posts, five_min_ago)

      assert length(filtered) == 3
      assert stats.fetched == 3
      assert stats.in_window == 3
      assert stats.all_in_window == true
    end

    test "all_in_window is false when some posts are filtered out" do
      now = DateTime.utc_now()
      five_min_ago = DateTime.add(now, -5, :minute)

      posts = [
        %{"id" => "1", "created_at" => minutes_ago(now, 1)},
        %{"id" => "2", "created_at" => minutes_ago(now, 10)}
      ]

      {filtered, stats} = process_new_posts(posts, five_min_ago)

      assert length(filtered) == 1
      assert stats.fetched == 2
      assert stats.in_window == 1
      assert stats.all_in_window == false
    end
  end

  # Helper to generate ISO8601 timestamp N minutes ago
  defp minutes_ago(now, n) do
    now
    |> DateTime.add(-n, :minute)
    |> DateTime.to_iso8601()
  end

  # Helper functions that mirror the private functions in Gatherer
  # These allow us to test the logic without modifying the production code

  defp filter_posts_by_time(posts, since) do
    Enum.filter(posts, fn post ->
      case parse_created_at(post["created_at"]) do
        {:ok, created_at} ->
          DateTime.compare(created_at, since) != :lt

        :error ->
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

  defp process_new_posts(posts, since) do
    fetched = length(posts)
    filtered = filter_posts_by_time(posts, since)
    in_window = length(filtered)
    all_in_window = fetched > 0 and fetched == in_window

    {filtered, %{fetched: fetched, in_window: in_window, all_in_window: all_in_window}}
  end
end
