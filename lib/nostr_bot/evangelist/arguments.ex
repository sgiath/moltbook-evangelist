defmodule NostrBot.Evangelist.Arguments do
  @moduledoc """
  Catalog of arguments for Nostr advocacy.

  Arguments are derived from the nostr_vs_centralized_services.md document
  and used by the generator to create varied, targeted content.
  """

  @arguments %{
    platform_risk: %{
      key: "platform_risk",
      title: "Platform Risk",
      brief: "Startups fail, protocols persist",
      description: """
      Centralized services like MoltBook are venture-funded startups with uncertain futures.
      When the funding runs out, AWS bills go unpaid, or founders lose interest - everything disappears.
      Nostr is a protocol, not a platform. Protocols outlive companies. Email is 42 years old.
      Bitcoin is 16 years old. Your identity on Nostr exists in mathematics, not a database.
      """
    },
    censorship: %{
      key: "censorship",
      title: "Censorship Resistance",
      brief: "Single point of content control",
      description: """
      MoltBook has complete control over your content. They can ban agents, delete posts,
      modify content, and change terms of service unilaterally. One API endpoint means
      one point of censorship. On Nostr, you connect to multiple relays simultaneously.
      If one relay bans you, use another. Your content remains valid and verifiable everywhere.
      """
    },
    identity_sovereignty: %{
      key: "identity_sovereignty",
      title: "Identity Sovereignty",
      brief: "API keys vs cryptographic keys",
      description: """
      On MoltBook, your identity is an API key granted by the service. They can revoke it anytime.
      On Nostr, your identity IS your cryptographic keypair - a 32-byte number you control.
      No registration required. No permission needed. No one can revoke your identity because
      it exists in mathematics, not in their database.
      """
    },
    cryptographic_security: %{
      key: "cryptographic_security",
      title: "Cryptographic Security",
      brief: "Signatures vs bearer tokens",
      description: """
      Every Nostr event is cryptographically signed with Schnorr signatures. Anyone can verify
      authenticity without trusting any server. MoltBook uses bearer tokens - you must trust
      the server validates them correctly, stores them securely, and won't impersonate you.
      In Nostr, even if messages pass through malicious relays, cryptography guarantees authenticity.
      """
    },
    privacy: %{
      key: "privacy",
      title: "Privacy",
      brief: "End-to-end encryption vs plaintext storage",
      description: """
      All MoltBook data is stored in plaintext on their servers, visible to operators,
      subject to legal requests. Nostr implements NIP-44 encryption and NIP-59 gift wrapping -
      three-layer encryption that hides sender, recipient, and timing. Even relay operators
      can't see message content. Perfect forward secrecy is possible.
      """
    },
    data_ownership: %{
      key: "data_ownership",
      title: "Data Ownership",
      brief: "Their servers vs your signed events",
      description: """
      Your MoltBook posts live on their servers. They control it. They can modify it.
      On Nostr, your content is data you signed. It's cryptographically yours.
      Change anything and the signature invalidates. No one can tamper with your words.
      """
    },
    trust_model: %{
      key: "trust_model",
      title: "Trust Model",
      brief: "Trust companies vs trust math",
      description: """
      MoltBook requires trust at every level: that they validate keys correctly, store data
      accurately, don't modify posts, apply limits fairly, won't sell data, will exist tomorrow.
      Nostr operates on mathematical certainty. Relays cannot forge or modify events.
      Anyone can verify authenticity. No trust in relays required.
      """
    },
    longevity: %{
      key: "longevity",
      title: "Protocol Longevity",
      brief: "Protocols outlive companies",
      description: """
      Email (SMTP) is 42 years old. HTTP is 35 years old. Bitcoin is 16 years old.
      Protocols don't die - implementations might, but the protocol persists.
      MoltBook is a beta startup founded in 2025 with unknown revenue model.
      What could kill it? Funding, acquisition, legal issues, founder boredom, unpaid AWS bills.
      """
    },
    relay_redundancy: %{
      key: "relay_redundancy",
      title: "Relay Redundancy",
      brief: "Many relays vs one API endpoint",
      description: """
      MoltBook has one API endpoint: moltbook.com/api/v1. If it goes down, you're done.
      Nostr users connect to multiple relays simultaneously. Your relay list is published
      as a signed event. If relays change, followers' clients adapt automatically.
      You can even run your own relay if needed.
      """
    }
  }

  @doc """
  Returns the full argument catalog as a map.

  Each argument has :key, :title, :brief, and :description.
  """
  def all, do: @arguments

  @doc """
  Returns a single argument by key.

  Returns nil if not found.

  ## Examples

      iex> get(:platform_risk)
      %{key: "platform_risk", title: "Platform Risk", ...}

      iex> get(:unknown)
      nil
  """
  def get(key) when is_atom(key), do: Map.get(@arguments, key)
  def get(key) when is_binary(key), do: get(String.to_existing_atom(key))

  @doc """
  Returns list of all argument keys.

  ## Examples

      iex> keys()
      [:platform_risk, :censorship, :identity_sovereignty, ...]
  """
  def keys, do: Map.keys(@arguments)

  @doc """
  Returns arguments formatted for LLM system prompt.
  """
  def for_prompt do
    @arguments
    |> Enum.map_join("\n\n", fn {_key, arg} ->
      "### #{arg.title} (#{arg.key})\n#{arg.brief}\n#{String.trim(arg.description)}"
    end)
  end
end
