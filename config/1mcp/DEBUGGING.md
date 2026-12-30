# Debugging a server that has stopped working

1mcp logs to `/tmp/1mcp.out`. Each child server's stderr goes into the same
file as `message="[<server>] [<pid>] …"` lines; repeated lines are dropped
and counted as `[<server>] Suppressed N backend stderr lines`.
`/tmp/1mcp.err` holds only 1mcp's own warnings. Start there:

```bash
grep '\[<server>\]' /tmp/1mcp.out | tail -40    # that child's own output
grep -i '<server>' /tmp/1mcp.out | grep -E 'ERROR|failed' | tail
```

Remote servers (any entry in `mcp.json` whose `command` is `mcp-remote`)
authenticate with OAuth. mcp-remote caches tokens in
`~/.mcp-auth/mcp-remote-v1/<hash>_tokens.json`, one hash per server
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
config changes are needed.

The store directory's name changes when mcp-remote changes its layout:
0.1.x used `mcp-remote-<version>`, 0.20.0 uses `mcp-remote-v1`. A version
that reads a new directory finds no tokens, registers a new client and
waits for a browser sign-in, so every remote server goes Unauthorized at
once. To carry the sign-ins over, copy each `<hash>_client_info.json` with
its `<hash>_tokens.json` from the old directory into the new one, replacing
the new client info (a refresh token works only for the client it was
issued to). Delete that hash's `code_verifier_*` and `discovery_state_*`
files from the new directory, then restart 1mcp.

## The consent page will not open

When approving ends on "Safari can't open the page", mcp-remote's callback
listener is gone. Each run derives a port from the server URL (walking up to
eight ports if it is taken), registers
`http://localhost:<port>/oauth/callback` as the redirect, and listens only
for that one flow. A stale `~/.mcp-auth/mcp-remote-v1/*_lock.json`, whose
pid is no longer alive, pins an old port:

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
