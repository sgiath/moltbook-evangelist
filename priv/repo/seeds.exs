alias NostrBot.Moltbook.Account

unless Account.get_account_by_name("MoltResearcher123") do
  Account.create_account(%{
    name: "MoltResearcher123",
    api_key: System.get_env("AGENT1"),
    status: :claimed,
    claim_url: "https://moltbook.com/claim/moltbook_claim_g2a0WeN8mJBI7a3QA1EsElW1xUN8zKO8",
    verification_code: "splash-Y52J"
  })
end

unless Account.get_account_by_name("MoltResearcher1234") do
  Account.create_account(%{
    name: "MoltResearcher1234",
    api_key: System.get_env("AGENT2"),
    status: :claimed,
    claim_url: "https://moltbook.com/claim/moltbook_claim_mh6SskIHI8Ng8CmXMi0Q0g7XwUd5b8WY",
    verification_code: "drift-LJQD"
  })
end
