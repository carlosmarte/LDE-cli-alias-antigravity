# AGENTS.md

Instructions for AI coding agents working in or with this repository.

## What this repo is

A single shell file, `agy.sh`, that defines `ag*` aliases and six small functions around the
Antigravity CLI (`agy`). There is no build, no tests, and no dependencies. See `README.md` for
what each shortcut does.

## Task: install `agy.sh` into the user's `~/.zshrc`

When a user asks you to install, set up, or enable the Antigravity aliases, follow this
procedure. **Do not download, write, or edit anything until the user has confirmed the plan in
step 2.**

### 1. Decide the install path

- **Default:** `/Users/Shared/LDE/cli-aliases/agy.sh`
- Use the default unless the user names a different location.
- The default directory may not exist yet. Plan to create it with `mkdir -p`.

### 2. Ask and confirm before doing anything

Present the plan to the user in one short message and wait for an explicit yes. The plan must
state:

1. The source: `https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-antigravity/main/agy.sh`
   (or the local checkout path if the repo is already cloned on this machine).
2. The destination file (the default path above, or the user's override).
3. That `~/.zshrc` will be appended with a `source` line guarded by a file-exists check, unless
   it already loads the destination (see step 4).
4. Whether the destination file already exists and will be overwritten.
5. Whether `~/.zshrc` already contains an `agy.sh` source line or a loop that sources every
   file in the destination directory (if so, you will not add a duplicate).
6. Whether any other sourced file defines the same names. Check with
   `grep -nE 'alias ag[a-z!]*=' ~/.zshrc "$(dirname "$DEST")"/*.sh`. Whichever file is sourced
   last wins, so name each overlap and say which definition will take effect.
7. Whether `ag` (The Silver Searcher) or `age` (the encryption tool) is installed. Check with
   `command -v ag age`. The aliases shadow those binaries in interactive shells, so say so if
   either is present.

Offer the user the chance to change the destination path. If the user declines or does not
answer, stop. Do not proceed on an assumed yes.

### 3. Pull the file

Only after confirmation:

```sh
mkdir -p "$(dirname "$DEST")"
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-antigravity/main/agy.sh -o "$DEST"
```

If the repo is already cloned locally, copying `agy.sh` from the checkout is acceptable instead
of `curl`. If `curl` fails, report the error and stop. Do not fall back to writing the aliases
from memory.

Sanity-check the download before installing it: the file should be plain text containing only
comments, the `AGY_BIN` assignment, `alias ag...` lines, one `unalias` line, and the functions
`agsc`, `agysc!`, `agrf`, `agq`, `agqd` and `agd`. If it contains anything else, stop and show it
to the user.

### 4. Wire it into `~/.zshrc`

First check for an existing line:

```sh
grep -nE 'agy\.sh|cli-aliases' ~/.zshrc
```

If a line already sources the chosen destination, or a loop sources every `*.sh` file in its
directory, skip this step. If a line sources `agy.sh` from a different path, tell the user and
ask whether to replace it. Otherwise append:

```sh
cat >> ~/.zshrc <<'ZSH'

# LDE-cli-alias-antigravity aliases
[ -f /Users/Shared/LDE/cli-aliases/agy.sh ] && source /Users/Shared/LDE/cli-aliases/agy.sh
ZSH
```

Substitute the real destination if the user chose a different path. Append only. Do not rewrite
or reorder other content in `~/.zshrc`, and do not touch `~/.zprofile`, `~/.bashrc`, or any other
shell file unless the user asks.

### 5. Check the prerequisites

```sh
command -v agy || ls -l "$HOME/.local/bin/agy"
command -v fzf
```

- If the Antigravity CLI is not installed, say so. The aliases are harmless but will not run.
- If `fzf` is missing, tell the user that `agrf` will print the conversation list instead of
  opening a picker. Do not install `fzf` unless the user asks.

### 6. Verify

Load the file in a clean zsh so the user's current shell and other alias files are not involved:

```sh
zsh -fc 'source "$1" && alias | grep -cE "^ag" && whence -w agsc "agysc!" agrf agq agqd agd' _ "$DEST"
```

Expect `31`, followed by six lines ending in `function`. Then tell the user to run
`source ~/.zshrc` or open a new terminal, and show them `agc` and `agp` as the two shortcuts to
try first.

Do not launch an interactive session, a headless query (`agq`, `agqd`), `agup`, `agclean`,
`agcompact` or `agrcd start` to verify the install. Those start real sessions, spend quota,
change the installed CLI, modify saved conversations, or register a daemon.

### Summary of guard rails

- Default destination: `/Users/Shared/LDE/cli-aliases/agy.sh`.
- Always ask and confirm before pulling the file and before editing `~/.zshrc`.
- Never overwrite an existing destination file or `~/.zshrc` line without saying so first.
- Append to `~/.zshrc`; never rewrite it.
- Never delete or edit another alias file to resolve a name overlap without the user's say-so.

## Task: update an existing install

Re-run step 3 to the same destination (confirm first, since it overwrites), then step 6.
`~/.zshrc` does not need to change.

## Task: uninstall

Confirm first, then remove the `source` block from `~/.zshrc` (if step 4 added one) and delete
the destination file.

## Using the shortcuts as an agent

Shell aliases are not loaded in the non-interactive shells agents run commands in. If a user
asks you to run one, run the underlying `agy` command from the README table instead. Do not add
`--dangerously-skip-permissions` to a command unless the user asked for the shortcut that
includes it.

## Editing `agy.sh`

- Keep the naming matrix: `ag` prefix, then `c`, `r`, `i`, `p`, `e`, `a`, `y`, `s` suffixes.
- Never define an alias or function named `agy`. It would shadow the binary.
- Keep each alias on one line, single-quoted, with a trailing `#` comment. Single quotes make
  `$AGY_BIN` expand when the alias runs, which keeps paths with spaces intact.
- Use a function only when an alias cannot do the job, and add its name to the `unalias` line.
- In the headless functions, keep `-p` as the last flag, directly before the prompt.
- The file must keep working in both zsh and bash.
- Check every flag against `agy --help` before adding it.
- Keep the README tables and the expected alias count in step 6 in sync with the file.
