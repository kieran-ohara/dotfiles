# CLAUDE.md

## Setup

dotbot deploys the repo: `./install macos` applies `os/default/` and then
`os/macos/`. Tree-sitter parsers are built separately:

```bash
./local/share/scripts/build-parsers ./local/share/nvim/site/pack/treesitter/start/nvim-treesitter/lua/nvim-treesitter/parsers.lua
```

## Client Projects and Secrets

Each client gets a work root at `~/src/<client>` holding their repositories.
Environment and secrets are configured **once at that root** and inherited by
everything beneath it — repositories, worktrees, and any future clone — because
mise walks up the directory tree. Nothing is ever written into a client's own
repository.

Three files make up the chain:

| File | Written by | Tracked |
|---|---|---|
| `.mise.toml` | dotbot symlink to `client/<name>/.mise.toml` | yes |
| `.env` | 1Password, as a mounted Environment | no |
| `.env.local` | you, by hand | no |

`.mise.toml` declares the toolchain and the client's identity — the non-secret
values that select which account to act as:

```toml
[tools]
node = "24.10.0"

[env]
GH_REQUIRED_ACCOUNT = "kieran-ohara"
_.file = [
  { path = ".env", redact = true },
  ".env.local",
]
```

`_.file` is ordered, so **`.env.local` overrides `.env`** — that is the slot for
local experiments, never for a shared secret. `redact = true` registers `.env`
values for masking in mise's task output.

**Secrets come from a mounted 1Password Environment, not `op inject`.** The
Environment is mounted directly as `~/src/<client>/.env`, so 1Password owns the
file and a rotation in the vault is live immediately. Do not add an `op inject`
step for a client: rendering a template writes a plaintext snapshot that goes
stale the moment the secret rotates, and only refreshes on the next `./install`.

> **These mounts report `size=0` to `stat` and `ls`.** They are served through a
> virtual filesystem. Read them (`wc -lc`, `grep`) or check `mise env -C
> ~/src/<client>` before concluding a mount is empty.

A client's conventions are inherited the same way. `client/<name>/CLAUDE.md`
is symlinked to `~/src/<name>/CLAUDE.md`, and Claude Code loads a CLAUDE.md
from every directory above the one it starts in, so the file applies to every
session beneath that root and to none outside it. Rules that hold only for
one client go there, not in the global `config/claude/CLAUDE.md`.

`client/irkb/CLAUDE.md` holds the conventions for repositories worked solo on
GitHub, and is linked into both `~/src/irkb` and `~/src/personal`, so a
client with its own way of working never loads it.

Adding a client:

1. Create `client/<name>/.mise.toml` and, where the client has conventions of
   its own, `client/<name>/CLAUDE.md`.
2. Add `~/src/<name>` to `create:` and a link for each of those files to
   `link:` in `os/macos/install.conf.yaml`.
3. Create a 1Password Environment and mount it at `~/src/<name>/.env`.

`config/zsh/.zshenv.secrets.tmpl` remains on `op inject` deliberately: 1mcp
needs those variables in the launch agent's environment at startup, which a
directory-scoped `.env` cannot reach.

## MCP (Model Context Protocol) Configuration

Claude Desktop and other Claude tools connect to MCP servers via **1mcp** relay:

```
Claude Desktop / Claude Code
            ↓
    http://localhost:3050/sse
            ↓
         1mcp (relay)
            ↓
    MCP Servers (playwright, obsidian, mochi, xero, context7, etc.)
```

**Key files:**
- `config/claude-desktop/claude_desktop_config.json` - Claude Desktop config
- `config/1mcp/mcp.json` - 1mcp server configuration
- `config/mise/config.toml` - MCP server dependencies (npm packages)
- `config/zsh/.zshenv.secrets.tmpl` - Environment variable template
- `os/macos/me.kieranbamforth.1mcp.plist` - Launch agent for 1mcp

**Dependencies** are managed via mise in `config/mise/config.toml`:
```toml
"npm:@1mcp/agent" = "latest"
"npm:@playwright/mcp" = "latest"
"npm:@xeroapi/xero-mcp-server" = "latest"
"npm:@mauricio.wolff/mcp-obsidian" = "latest"
"npm:@fredrika/mcp-mochi" = "latest"
```

**Environment variables** use 1Password injection:
1. Template at `config/zsh/.zshenv.secrets.tmpl` contains `op://` references
2. During install, `op inject` generates `~/.zshenv.secrets` with actual values
3. Shell sources secrets, 1mcp passes them to stdio-based MCP servers

**Helper function:** `claudeaddmcp` adds MCP servers to Claude Code with built-in support for common servers.

**Restart 1mcp:** `launchctl kickstart -k gui/$(id -u)/1mcp.local.job`

### Debugging a server that has stopped working

1mcp logs to `/tmp/1mcp.out` (its own log) and `/tmp/1mcp.err` (stderr of
every child server, prefixed by the child's pid). Start there:

```bash
grep '<server>' /tmp/1mcp.out | tail            # 1mcp's view: connected / failed
grep -n '<server url>' /tmp/1mcp.err | tail     # find the child's pid
grep -n '^\[<pid>\]' /tmp/1mcp.err | tail -40    # that child's own output
```

Remote servers (any entry in `config/1mcp/mcp.json` whose `command` is
`mcp-remote`) authenticate with OAuth. mcp-remote caches tokens in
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
launchctl kickstart -k gui/$(id -u)/1mcp.local.job
```

The standalone run writes to the same `<hash>` the 1mcp child reads, so no
config changes are needed. Bumping `mcp-remote` in `config/mise/config.toml`
starts a fresh `mcp-remote-<version>` directory, so expect every OAuth server
to need this after an upgrade.

## Zsh Functions

Custom shell functions use zsh's autoload mechanism:

1. Create the function file in `local/share/functions/<function_name>` (no extension)
2. The function must be defined inside the file: `<function_name>() { ... }`
3. Add `autoload -Uz <function_name>` to `config/zsh/.zshrc`

For tab completions:
1. Create `local/share/functions/_<function_name>` with `#compdef <function_name>` header
2. Completions are autoloaded by `compinit` automatically (no manual autoload needed)

The fpath is configured in `config/zsh/.zshenv` to include `$XDG_DATA_HOME/functions`.
