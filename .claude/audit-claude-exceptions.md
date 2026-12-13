# Audit exceptions

Rules `/audit-claude-md` leaves where they are, by file and heading, with the
reason.

## config/claude/CLAUDE.md

### Work stores

Stays global. Any session may need a client's history, and the one-writer
guard has to be in force before a session writes to the vault.

### Lambda

Stays always-on. Handler files share no common path and no skill is invoked
to write one, so nothing would load the rule where it applies.

### Cleaning up worktrees

Stays always-on. It works on one workspace; prune-branches sweeps the whole
repository and is too heavy for that.

### Jira, Bitbucket

Stay global. `j` and `bkt` are machine-wide, so a second client on Jira or
Bitbucket needs these rules too.

## client/irkb/CLAUDE.md

### Stacks

The clean-up bullets stay. They work on one feature's stack; prune-branches
sweeps the whole repository and is too heavy for that.

### `specs/` belongs to spec-kit

Stays always-on. It has to be in force before a note is written under
`specs/`, which is when a `specs/**` rule would load.
