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

Two secrets files sit outside this chain, because what reads them runs under
no client root: `config/1mcp/.env.tmpl` for 1mcp (see below), and
`config/zsh/.zshenv.secrets.tmpl`, which `./install` renders with `op inject`
into `~/.zshenv.secrets` for every shell.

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
- `config/claude-desktop/claude_desktop_config.json.tmpl` - Claude Desktop config
- `config/1mcp/mcp.json` - 1mcp server configuration
- `config/mise/config.toml` - 1mcp and the stdio MCP servers, as npm packages
- `config/1mcp/.env.tmpl` - `op://` references for the servers' secrets
- `os/macos/me.kieranbamforth.1mcp.plist` - Launch agent for 1mcp
- `local/share/scripts/1mcp-serve` - what the launch agent runs

1mcp starts under `op run` over `.env.tmpl`, so only while the 1Password app
is running and unlocked. When 1mcp stops, a dialog on the user's screen
gives the reason and a Restart button; nothing listens on `:3050` until the
user clicks it.

**Helper function:** `claudeaddmcp` adds MCP servers to Claude Code with built-in support for common servers.

**Restart 1mcp:** `launchctl kickstart -k gui/$(id -u)/1mcp.local.job`

When an MCP server stops working, fails to connect or reports Unauthorized,
read `config/1mcp/DEBUGGING.md`.

## Zsh Functions

Custom shell functions use zsh's autoload mechanism:

1. Create the function file in `local/share/functions/<function_name>` (no extension)
2. The function must be defined inside the file: `<function_name>() { ... }`
3. Add `autoload -Uz <function_name>` to `config/zsh/.zshrc`

For tab completions:
1. Create `local/share/functions/_<function_name>` with `#compdef <function_name>` header
2. Completions are autoloaded by `compinit` automatically (no manual autoload needed)

The fpath is configured in `config/zsh/.zshenv` to include `$XDG_DATA_HOME/functions`.
