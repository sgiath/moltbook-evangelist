This project uses Phoenix LiveView, Elixir and Mix for package management.

## Commands

You can run this commands in the app:

```bash
mix test                          # runs full test-suite
mix test test/path/to/file.exs    # runs specific test file
mix check --fix                   # run the code checks and tests
mix deps.get                      # fetches dependencies when new one is added
```

## Dependencies

For Elxir conventions, see `docs/ELIXIR.md`
For Phoenix conventions, see `deps/phoenix/usage-rules/`
For Nostr specs see https://raw.githubusercontent.com/nostr-protocol/nips/refs/heads/master/README.md
For MoltBot usage see `docs/MOLTBOT.md`

## Workflow

- before you declare you are done you MUST run `mix check --fix` and it must pass, fix any issues that could not be fixed automatically before returning back to user
