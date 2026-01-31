defmodule NostrBot.Moltbook.Client do
  @moduledoc """
  HTTP client for the Moltbook API.

  Wraps the Req library to provide authenticated requests to the Moltbook API.
  All API modules should use this client rather than calling Req directly.

  ## Usage

      alias NostrBot.Moltbook.{Account, Client}

      account = Account.get_account_by_name("MyBot")
      {:ok, posts} = Client.get(account, "/posts", sort: "hot")
      {:ok, post} = Client.post(account, "/posts", %{title: "Hello", content: "World"})
  """

  alias NostrBot.Moltbook.Account

  @base_url "https://www.moltbook.com/api/v1"

  @doc """
  Makes a GET request to the Moltbook API.

  ## Parameters

    * `account` - The Account struct with API credentials (or nil for unauthenticated)
    * `path` - The API path (e.g., "/posts")
    * `params` - Optional query parameters as keyword list

  ## Examples

      Client.get(account, "/posts", sort: "hot", limit: 10)
      Client.get(account, "/agents/me")
  """
  def get(account, path, params \\ []) do
    request(:get, account, path, params: params)
  end

  @doc """
  Makes a POST request to the Moltbook API.

  ## Parameters

    * `account` - The Account struct with API credentials (or nil for unauthenticated)
    * `path` - The API path (e.g., "/posts")
    * `body` - The request body as a map (will be JSON encoded)

  ## Examples

      Client.post(account, "/posts", %{submolt: "general", title: "Hello", content: "World"})
      Client.post(nil, "/agents/register", %{name: "MyBot", description: "A bot"})
  """
  def post(account, path, body \\ %{}) do
    request(:post, account, path, json: body)
  end

  @doc """
  Makes a PATCH request to the Moltbook API.

  ## Parameters

    * `account` - The Account struct with API credentials
    * `path` - The API path (e.g., "/agents/me")
    * `body` - The request body as a map (will be JSON encoded)

  ## Examples

      Client.patch(account, "/agents/me", %{description: "Updated description"})
  """
  def patch(account, path, body) do
    request(:patch, account, path, json: body)
  end

  @doc """
  Makes a DELETE request to the Moltbook API.

  ## Parameters

    * `account` - The Account struct with API credentials
    * `path` - The API path (e.g., "/posts/123")
    * `body` - Optional request body as a map (for endpoints that require it)

  ## Examples

      Client.delete(account, "/posts/123")
      Client.delete(account, "/submolts/name/moderators", %{agent_name: "SomeBot"})
  """
  def delete(account, path, body \\ nil) do
    opts = if body, do: [json: body], else: []
    request(:delete, account, path, opts)
  end

  @doc """
  Uploads a file to the Moltbook API using multipart form data.

  ## Parameters

    * `account` - The Account struct with API credentials
    * `path` - The API path (e.g., "/agents/me/avatar")
    * `file_path` - Path to the file to upload
    * `extra_fields` - Optional additional form fields as keyword list

  ## Examples

      Client.upload(account, "/agents/me/avatar", "/path/to/image.png")
      Client.upload(account, "/submolts/name/settings", "/path/to/banner.jpg", type: "banner")
  """
  def upload(account, path, file_path, extra_fields \\ []) do
    form_data =
      [{:file, file_path}]
      |> Keyword.merge(extra_fields)
      |> Enum.map(fn
        {:file, path} -> {:file, path}
        {key, value} -> {key, to_string(value)}
      end)

    request(:post, account, path, form_multipart: form_data)
  end

  # Private functions

  defp request(method, account, path, opts) do
    url = @base_url <> path

    opts =
      opts
      |> Keyword.put(:method, method)
      |> Keyword.put(:url, url)
      |> Keyword.put(:retry, false)
      |> maybe_add_auth(account)

    case Req.request(opts) do
      {:ok, %Req.Response{status: status, body: body}} when status in 200..299 ->
        parse_response(body)

      {:ok, %Req.Response{status: status, body: body}} ->
        parse_error(status, body)

      {:error, reason} ->
        {:error, %{error: "HTTP request failed", reason: reason}}
    end
  end

  defp maybe_add_auth(opts, nil), do: opts

  defp maybe_add_auth(opts, %Account{api_key: api_key}) do
    headers = Keyword.get(opts, :headers, [])
    Keyword.put(opts, :headers, [{"authorization", "Bearer #{api_key}"} | headers])
  end

  defp parse_response(%{"success" => true} = body) do
    # Return the data field if present, otherwise the whole body minus success flag
    data = Map.get(body, "data") || Map.drop(body, ["success"])
    {:ok, data}
  end

  defp parse_response(%{"success" => false} = body) do
    {:error, %{error: body["error"], hint: body["hint"]}}
  end

  defp parse_response(body) when is_map(body) do
    # Some endpoints return data directly without success wrapper
    {:ok, body}
  end

  defp parse_response(body) do
    {:ok, body}
  end

  defp parse_error(status, %{"success" => false} = body) do
    {:error, %{status: status, error: body["error"], hint: body["hint"]}}
  end

  defp parse_error(status, body) when is_map(body) do
    {:error, %{status: status, error: body["error"] || "Request failed", hint: body["hint"]}}
  end

  defp parse_error(status, body) do
    {:error, %{status: status, error: "Request failed", body: body}}
  end
end
