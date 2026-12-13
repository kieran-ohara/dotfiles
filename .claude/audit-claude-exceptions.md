# Audit exceptions

Rules `/audit-claude-md` leaves where they are, by file and heading, with the
reason.

## config/claude/CLAUDE.md

### Lambda

Stays always-on. Handler files share no common path and no skill is invoked
to write one, so nothing would load the rule where it applies.

### Cleaning up worktrees

Stays always-on. It works on one workspace; prune-branches sweeps the whole
repository and is too heavy for that.

### Jira, Bitbucket

Stay global. `j` and `bkt` are machine-wide, so a second client on Jira or
Bitbucket needs these rules too.
