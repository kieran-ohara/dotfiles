---
name: tidy-claude-md
description: Tidy a CLAUDE.md - find rules stated twice and rules that belong to one client, settling one finding at a time.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Bash, Edit, AskUserQuestion
---

# Tidy a CLAUDE.md

Every rule has one **home**: stated once, in the file that loads exactly
where the rule applies. A **finding** is a rule with two homes or a rule in
the wrong one. Each finding goes to the user for a **ruling**, and the
ruling's wording is the wording written.

## 1. Read

Tidy the path given as the argument. With no argument, ask which file:
the global one (`config/claude/CLAUDE.md`) or the project's (`CLAUDE.md`).
The global one is live, so each edit takes effect at once.

Read the file whole, with every file it `@`-imports, and record each line
count. For the global file, read every `client/*/CLAUDE.md` as well.

## 2. List the rules with two homes

- **Across sections**: one rule under two headings.
- **Within a section**: bullets that say one thing in different words, or a
  closing sentence that repeats the opening.
- **General and special case**: a specific rule a fuller one already covers.
- **Conflict**: two rules on one matter that pull in different directions.

A client's file that disagrees with itself is a finding too.

The list is complete when every section has been read against every other
and against itself. Give the user the count.

## 3. Take one finding to a ruling at a time

Ask with AskUserQuestion, one finding per question:

- The question says "Finding N of M", names the rule in plain words and says
  where each copy sits.
- Every option carries a preview quoting the wording as it is and as it
  would be. The preview is what the user reads; text above the question is
  easily missed.
- The recommended option comes first, and one option keeps the file as it
  is.

A merge keeps every distinct point from each copy and drops only the
repetition, in the section the rule belongs to.

On a ruling, write the previewed wording and ask about the next finding. A
finding the user wants to discuss waits for their ruling.

Done when every finding has a ruling.

## 4. List the rules in the wrong home

This step applies to the global file.

The global file is home to what holds in every work root. A rule that holds
in only some roots belongs to those roots' file, which loads beneath them
and nowhere else. The user's own way of working is one of these: it holds
in the roots they own. A line declaring which file wins is a request the
model may not honour, so an overridden rule is still in the wrong home.

Read each `client/<name>/CLAUDE.md` against the global file and list every
disagreement, quoting both sides, as one of:

- **Overridden**: the client's file states its own rule.
- **Assumed**: the global rule takes the user's own repositories for granted
  (worked solo, a trunk's name, one host's CLI) and the client's file is
  silent.

Evidence comes from the roots: check each repository's remote before calling
a section host-specific, and mark a claim as inference where it rests on
one, such as a tool only one root's config mentions.

Done when every client file has been read against the global one and every
disagreement is sorted. Give the user the count.

## 5. Take each to a ruling

Ask as in step 3, one finding per question, with a preview for every option.
The options are the homes the rule could have:

- **Move the global rule** to the file of the roots it holds in.
- **Drop the client's rule**, so the global one holds there too.
- **Keep it global**: a tool or convention the user works with across roots.

On a ruling to move:

- The home is the tracked `client/<name>/CLAUDE.md`. Roots that share
  conventions share one file, linked into each; the project CLAUDE.md's
  "Adding a client" covers a new one.
- Wording moves intact; change only what leaned on its old position
  ("above", "additionally").
- Repair what stays behind: a list whose next item leaned on the one that
  left, a sentence split in two.

Done when every finding has a ruling and each moved rule has one home.

## 6. Report

Line counts before and after, each finding's ruling, what moved to which
file, the files left modified, and anything still awaiting a ruling.
