---
name: wrapup
description: Close out a work session by routing every open loop to a durable home - uncommitted code to git, decisions to memory, unfinished threads to a handoff or an explicit park. Use when the user signals the session is ending or pausing, even mid-sentence beside another request - "wrapup", "wrap-up", "wrap up", "랩업", "작업 마무리", "세션 정리", "정리하고 끝내자", "끝내자", "끊고 가자", "이만 접자", "compact", "context is running low", "let's continue later", "pick this up next time". Suggest it when a session ends with a dirty tree or unrecorded decisions.
argument-hint: "[optional: paths or concern to gate behind a PR]"
---

# Wrapup

A session ends with two debts: uncommitted changes, and the decisions and loose threads
that live only in the conversation. Both cost more to recover later, so route each one to
a durable home now. A status recap is not the deliverable; if nothing was written, say
that nothing was wrapped up.

**Done means** a successor with no context could resume or verify the work without asking
the user.

## Flow: survey, propose, confirm, execute

1. **Survey (read-only).** Read the repo's `CLAUDE.md` for its commit, branch and memory
   conventions. Collect uncommitted and unpushed work, decisions made, options ruled out,
   and unfinished threads. Take each thread's state from the repo or the forge, not from
   recall: a session remembers what it attempted, not what landed. Label anything you
   could not check as recalled. If nothing is open, say "이미 정리됨, 할 일 없음" and stop.
2. **Propose.** Show what would go into each commit (one concern each), what would go to
   memory, and what would be handed off or parked. For a long list, go one category at a
   time.
3. **Confirm.** Every write needs the user's approval first, routine commits included:
   commits, memory, handoff docs, PRs, branch deletion.
4. **Execute what was approved,** including the documentation step the repo's `CLAUDE.md`
   asks for after work.
5. **Report where things landed:** tree and branch state, commits and PRs, memory,
   handoffs, and what was parked and where.

## Where things go

| State | Home |
|---|---|
| Code, config, content | git: commit and push, or a PR |
| A rule Claude must follow | `CLAUDE.md`, or `.claude/rules/` with `paths:` if it covers only some files |
| A rule that must hold every time | a hook or a permission; `CLAUDE.md` is a request, not a guarantee |
| A fact, decision or rationale | `memory/` |
| A thread someone must resume | a handoff document |
| Work deferred on purpose | a visible park: an issue, a TODO or a noted line, never silent |

- **Branch policy comes from the repo.** Without one, routine commits go to the default
  branch, and a PR is for changes the user wants gated.
- **Check the remote's visibility.** If it is public, keep private or personal details out
  of everything written there: commits, PRs, memory, handoffs.

## Writing to memory

- **Rule or fact decides the home,** not size or how often it changes. `CLAUDE.md` is
  loaded in full every session; memory topic files are read on demand, so moving facts into
  `CLAUDE.md` raises the cost.
- **Keep each rule in one home.** Search the other before writing, and delete one side
  rather than keep both.
- **Supersede in the same edit.** When a new fact contradicts an old line, change or remove
  that line instead of adding beside it.
- **Verify counts, paths and names before writing them.** For a number that moves, record
  how to derive it.
- **Judge staleness against `git show HEAD:<path>`,** since uncommitted edits may be someone
  else's work in progress. If the two disagree, report it.
- **Don't remove a "don't do X" note because it looks unused.** Nothing happening is how it
  works.
- **Know whether the memory store is in git.** Claude Code's default store is local to the
  machine and has no history.
