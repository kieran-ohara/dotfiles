# Debugging a server that has stopped working

1mcp logs to `/tmp/1mcp.out` (its own log) and `/tmp/1mcp.err` (stderr of
every child server, prefixed by the child's pid). Start there:

```bash
grep '<server>' /tmp/1mcp.out | tail            # 1mcp's view: connected / failed
grep -n '<server url>' /tmp/1mcp.err | tail     # find the child's pid
grep -n '^\[<pid>\]' /tmp/1mcp.err | tail -40    # that child's own output
```

Remote servers (any entry in `mcp.json` whose `command` is `mcp-remote`)
authenticate with OAuth. mcp-remote caches tokens in
`~/.mcp-auth/mcp-remote-<version>/<hash>_tokens.json`, one hash per server
URL; the matching `<hash>_client_info.json` names the scopes, which is how
to tell which hash is which server.

`Failed to fetch items from client <server>: mcp-remote: Unauthorized` in
`1mcp.out` means that token file is missing or expired. The child will
print `Please authorize this client by visiting: <url>` followed by
`Browser opened automatically`, but the launch agent cannot complete a
browser login and the callback listener dies with the attempt, so the URL
in the log is already dead. Do not paste it. Re-authorise from a shell
instead, approve in the browser, Ctrl+C once it prints `Proxy established`,
then restart 1mcp:

```bash
mcp-remote <server url>
```

The standalone run writes to the same `<hash>` the 1mcp child reads, so no
config changes are needed. Bumping `mcp-remote` in `config/mise/config.toml`
starts a fresh `mcp-remote-<version>` directory, so expect every OAuth server
to need this after an upgrade.

## The consent page will not open

When approving ends on "Safari can't open the page", mcp-remote's callback
listener is gone. Each run picks a random port, registers
`http://localhost:<port>/oauth/callback` as the redirect, and listens only
for that one flow. A stale `~/.mcp-auth/mcp-remote-<version>/*_lock.json`,
whose pid is no longer alive, pins an old port:

```bash
cat ~/.mcp-auth/mcp-remote-*/*_lock.json      # pid and port
ps -p <pid>
lsof -nP -iTCP:<port> -sTCP:LISTEN
```

Delete the stale lock file, and its `_client_info.json` where the dead port
is baked into the redirect, then re-authorise from a shell as above.

## A server connects but its tools fail

1mcp gives a stdio child only a safe subset of its environment (`PATH`,
`HOME`, …), not the secrets `op run` loaded. A server that needs one sets
`inheritParentEnv: true` on its entry in `mcp.json`, optionally narrowed by
an `envFilter` list. Two substitutions look as if they work and pass the
literal placeholder instead, with no warning:

- `${VAR}` in `args` or `command` resolves against the safe subset only.
- `env: { X: "${X}" }` refers to itself: the key shadows the variable it
  names.
