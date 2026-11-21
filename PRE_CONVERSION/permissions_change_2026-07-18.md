# Claude Code permission policy — 2026-07-18

A personal policy that stops Claude Code from prompting on ordinary file/command
work, while still asking before anything **deletes or moves** files. It lives in a
Dropbox-synced file so it follows me across **all repos and all machines**.

---

## ⚑ On a NEW machine — do this first

The policy file itself syncs via Dropbox, but each new machine needs a one-time
symlink so Claude Code's global settings point at it. Run once per machine:

```sh
# 1. Make sure Dropbox has synced, so this file exists:
ls ~/Dropbox/claude/settings.json

# 2. Back up any existing global settings, then symlink to the Dropbox copy:
[ -e ~/.claude/settings.json ] && [ ! -L ~/.claude/settings.json ] && \
  mv ~/.claude/settings.json ~/.claude/settings.json.pre-symlink.bak
ln -sf ~/Dropbox/claude/settings.json ~/.claude/settings.json

# 3. Confirm it's a symlink pointing into Dropbox:
ls -la ~/.claude/settings.json
```

Then **restart Claude Code** so it reloads the settings. That's the whole setup —
after this the machine uses the same synced policy automatically, and any edit you
make to it on one machine propagates to the others through Dropbox.

> Note: if a machine uses a different home directory or Dropbox location, adjust
> the paths (and the `additionalDirectories` entry below, which is an absolute
> path). A path that doesn't exist on a given machine is simply ignored.

---

## Why

Claude was prompting for approval on essentially every file read/write and shell
command. Goal: stop the constant prompts for ordinary work, but still be asked
before anything **deletes or moves** files.

## What the policy does

**Allowed without prompting:**

| Rule | Effect |
|------|--------|
| `Read`, `Edit`, `Write`, `Glob`, `Grep` | All file reading, editing, writing, and searching |
| `Bash` | Running shell commands (MATLAB, git status/log, grep, python, …) |
| `additionalDirectories` → `…/Dropbox/Data/MODIS_L2/matchups_v2` | The matchup-data folder counts as a working directory, so reads/writes there don't prompt either |

**Still prompts for approval (the `ask` list):**

| Rule | Operation |
|------|-----------|
| `Bash(rm *)`, `Bash(rm)` | Deleting files |
| `Bash(rmdir *)` | Removing directories |
| `Bash(mv *)` | Moving / renaming files or folders |
| `Bash(trash *)` | Sending files to trash |
| `Bash(git rm *)` | Git-tracked deletion |
| `Bash(git mv *)` | Git-tracked move / rename |

The `ask` rules take precedence over the broad `Bash` allow, so a delete or move
always stops for approval even though ordinary commands run without one.

## Where it lives (the Dropbox-symlink setup)

- **Real file:** `~/Dropbox/claude/settings.json` — synced by Dropbox, so it is
  **machine-independent** (same file on every machine).
- **Hook-in point:** `~/.claude/settings.json` is a **symlink** to that Dropbox
  file. Because it's Claude Code's *global* (user-level) settings, the policy is
  also **repo-independent** — it applies in every project, not just this one.
- **Why global, not the project file:** Claude Code auto-writes approved one-off
  rules into a project's `.claude/settings.local.json`, and that auto-write kept
  overwriting a hand-authored policy placed there. The global file is never
  auto-rewritten, so the policy stays put.
- This file also carries the `tui: fullscreen` preference, so that syncs too.

## The exact file contents (`~/Dropbox/claude/settings.json`)

```json
{
  "tui": "fullscreen",
  "permissions": {
    "allow": ["Read", "Edit", "Write", "Glob", "Grep", "Bash"],
    "ask": [
      "Bash(rm *)",
      "Bash(rm)",
      "Bash(rmdir *)",
      "Bash(mv *)",
      "Bash(trash *)",
      "Bash(git rm *)",
      "Bash(git mv *)"
    ],
    "additionalDirectories": [
      "/Users/petercornillon/Dropbox/Data/MODIS_L2/matchups_v2"
    ]
  }
}
```

## Notes / caveats

- **Belt-and-suspenders:** independent of these settings, Claude is instructed to
  confirm before destructive or hard-to-reverse actions, so even a rule gap should
  still stop for approval. To keep the `ask` rules reliable, deletes/moves are
  always issued as plain `rm …` / `mv …` (not buried inside a compound
  `… && rm …`), which is what the patterns match.
- **Takes effect on restart.** After creating/repointing the symlink, restart
  Claude Code so it reloads the global settings.
- **Project-local leftovers.** This repo's `.claude/settings.local.json` may still
  hold stray auto-added allow rules from earlier sessions; they're redundant now
  that the global policy is in force and can be cleared at any time. That file is
  git-ignored, so it is never committed.
- **Absolute data path.** The `additionalDirectories` entry is an absolute path
  tied to this user/home; it is ignored on any machine where that path doesn't
  exist.
