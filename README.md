# LDE-cli-alias-antigravity

Shell aliases around the Antigravity CLI (`agy`) so common launch modes are a few keystrokes:
continue, resume, plan, auto, bypass permissions, sandbox, max effort, remote agents, and one-shot
queries. Everything lives in a single file, [`agy.sh`](agy.sh), and works in zsh and bash.

This is the `agy` counterpart of
[LDE-cli-alias-claude](https://github.com/carlosmarte/LDE-cli-alias-claude) and follows the same
naming convention.

## Naming matrix

Shortcuts start with `ag`. Suffixes combine, for example `agyyc` is YOLO + continue. Nothing
redefines `agy` itself, so scripts and `agy <subcommand>` keep working.

| Suffix | Flag |
|---|---|
| `c` | `-c` / `--continue` (most recent conversation) |
| `r` | `-r` / `--resume` (conversation id, required) |
| `i` | `-i` / `--prompt-interactive` (seed an interactive session with a prompt) |
| `p` | `--mode plan` |
| `e` | `--mode accept-edits` |
| `a` | `--mode auto` |
| `y` | `--dangerously-skip-permissions` (YOLO) |
| `s` | `--sandbox` (terminal restrictions enabled) |

## Quick reference

| Shortcut | Mode / Effort | Permissions | Session behavior |
|---|---|---|---|
| `ag` / `agc` / `agr <id>` | Default | Standard | Fresh / continue / resume by id |
| `agrf` | Default | Standard | Resume from an `fzf` picker |
| `agi "prompt"` | Default | Standard | Fresh interactive, seeded with a prompt |
| `agp` | `plan` (`xhigh`) | Standard | High-effort architecture and planning |
| `age` / `aga` / `agac` | `accept-edits` / `auto` | Per mode | Fresh / fresh / continue |
| `agyy` / `agyyc` / `agyyr <id>` / `agyyi` | Default | Bypassed | Fresh / continue / resume / seeded |
| `agys` / `agysc` / `agysi` | Default + `--sandbox` | Bypassed | Fresh / continue / seeded |
| `agmax` / `agmaxy` / `agmaxyc` | `max` effort | Standard / bypassed | Fresh / fresh / continue |
| `agrem` / `agremy` | Remote agents | Standard / bypassed | Fresh |
| `agq question` | `-p` (`low`) | Non-interactive | One-shot answer, 60s timeout |
| `agqd question` | `-p` (`xhigh`) | Bypassed | One-shot answer with tools |

Every shortcut with `y` in the matrix position, plus `agy!`, `agysc!` and `agqd`, bypasses
permission prompts.

## Differences from the `claude` shortcuts

- **Seeding a prompt.** `claude "do X"` starts an interactive session with a prompt. `agy` uses
  `-i` for that (`agi "do X"`); `-p` runs headlessly and exits.
- **Resume needs an id.** `claude -r` opens a picker. `agy -r` is an alias for
  `--conversation <id>`, and listing lives under `agy conversations`. `agrf` bridges the gap.
- **Modes and bypass are separate.** `--mode` takes `accept-edits`, `auto` or `plan`;
  `--dangerously-skip-permissions` auto-approves every tool; `--sandbox` restricts the terminal.
- **No system prompt file flag.** Personas are bound with `--agent <name>` or per-session
  `--settings <file-or-json>`, so there is no `fable*` profile here.
- **Effort includes `none`.** `--effort` accepts `none`, `low`, `medium`, `high`, `xhigh`, `max`.

| Workflow | Claude shortcut | Antigravity shortcut |
|---|---|---|
| Fresh session | `cl` | `ag` |
| Continue latest | `clc` | `agc` |
| Resume picker / by id | `clr` | `agrf` / `agr <id>` |
| Seed interactive prompt | `cl "prompt"` | `agi "prompt"` |
| Plan | `clp` / `fablep` | `agp` |
| Accept edits / auto | `cle` | `age` / `aga` |
| YOLO fresh / continue | `cldy` / `cldyc` | `agyy` / `agyyc` |
| YOLO sandboxed | none | `agys` / `agysc` |
| Max effort YOLO | `fabley` | `agmaxy` |
| Debug session | `cld` | `agd` |
| Smart continue | `clsc` | `agsc` |
| Fast one-shot | `clq "prompt"` | `agq prompt` |
| Quota check | none | `agstat` |

## Aliases

`agy` below stands for `$AGY_BIN`, and `<yolo>` stands for `--dangerously-skip-permissions`.

| Alias | Runs | What it does |
|---|---|---|
| `ag` | `agy` | Starts a fresh session. |
| `agc` | `agy -c` | Continues the most recent conversation. |
| `agr` | `agy -r` | Resumes a conversation by id. |
| `agi` | `agy -i` | Starts an interactive session seeded with a prompt. |
| `agp` | `agy --mode plan --effort xhigh` | Plan mode at `xhigh` effort. |
| `age` | `agy --mode accept-edits` | Fresh session with file edits auto-accepted. |
| `aga` | `agy --mode auto` | Fresh session in auto mode. |
| `agac` | `agy --mode auto -c` | Continue in auto mode. |
| `agy!` | `agy <yolo>` | Fresh session with permission prompts bypassed. Same as `agyy`. |
| `agyy` | `agy <yolo>` | Fresh session with permission prompts bypassed. |
| `agyyc` | `agy <yolo> -c` | Continue, permissions bypassed. |
| `agyyr` | `agy <yolo> -r` | Resume by id, permissions bypassed. |
| `agyyi` | `agy <yolo> -i` | Seeded with a prompt, permissions bypassed. |
| `agys` | `agy --sandbox <yolo>` | Fresh sandboxed session, permissions bypassed. |
| `agysc` | `agy --sandbox <yolo> -c` | Continue, sandboxed, permissions bypassed. |
| `agysi` | `agy --sandbox <yolo> -i` | Seeded with a prompt, sandboxed, permissions bypassed. |
| `agmax` | `agy --effort max` | Fresh session at `max` effort. |
| `agmaxy` | `agy --effort max <yolo>` | `max` effort, permissions bypassed. |
| `agmaxyc` | `agy --effort max <yolo> -c` | Continue, `max` effort, permissions bypassed. |
| `agrem` | `agy --remote-agent` | Runs the session's conversations on remote agents. |
| `agremy` | `agy --remote-agent <yolo>` | The same, with permissions bypassed. |
| `agrc` | `agy --remote-control` | Starts a session with a remote connection for web / mobile. |
| `agrcd` | `agy remote-control` | Remote Control daemon: `agrcd start`, `status` or `stop`. |
| `agls` | `agy conversations list` | Lists saved conversations and disk usage. |
| `agclean` | `agy conversations clean` | Deletes old or specific saved conversations. |
| `agcompact` | `agy conversations compact` | Shrinks idle conversations and keeps the originals as backups. |
| `agmodels` | `agy models` | Lists available models. |
| `agagents` | `agy agents` | Lists available agents. |
| `agmcp` | `agy mcp` | Manages MCP servers. |
| `agstat` | `agy usage` | Shows account quota usage. |
| `agup` | `agy update && agy changelog` | Updates the CLI, then shows the changelog. |

## Functions

| Function | What it does |
|---|---|
| `agsc` | Continues the most recent conversation, or starts fresh if that fails. |
| `agysc!` | The same, with permissions bypassed. Not to be confused with `agysc`, the sandboxed continue alias. |
| `agrf` | Pipes `agy conversations list` into `fzf` and resumes the selected conversation. Without `fzf` it prints the list. |
| `agq question` | One-shot headless answer at `low` effort with slash commands and skills disabled and a 60 second timeout. |
| `agqd question` | One-shot headless answer at `xhigh` effort with permissions bypassed, so tools run unprompted. |
| `agd` | Starts a session that writes the CLI log to `$TMPDIR/agy-debug-<timestamp>.log` and prints the path. |

`agsc` and `agysc!` hide error output from the continue attempt, and they start a fresh session
whenever the continued one exits with an error, not only when there was nothing to continue.

`agq` and `agqd` join all their arguments into one prompt, so quotes are optional. To pass extra
flags, run `agy -p` directly.

`agrf` takes the first column of the selected line as the conversation id.

## Name collisions

`ag` is also the name of The Silver Searcher and `age` is also the name of the age encryption
tool. If you use either, the alias shadows it in interactive shells. Run the real binary with
`command ag` / `command age`, or delete the alias line from your copy of `agy.sh`.

## Configuration

Set the variable before the file is sourced to override it.

| Variable | Default | Purpose |
|---|---|---|
| `AGY_BIN` | `$HOME/.local/bin/agy` if it exists, otherwise `agy` from `PATH` | The Antigravity CLI executable. |

Paths containing spaces are supported.

## Install

The aliases are sourced from `~/.zshrc`. The recommended location for the file is
`/Users/Shared/LDE/cli-aliases/agy.sh` so it is shared across users on the machine, but any path
works.

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-antigravity/main/agy.sh \
  -o /Users/Shared/LDE/cli-aliases/agy.sh

# add once to ~/.zshrc
cat >> ~/.zshrc <<'ZSH'

# LDE-cli-alias-antigravity aliases
[ -f /Users/Shared/LDE/cli-aliases/agy.sh ] && source /Users/Shared/LDE/cli-aliases/agy.sh
ZSH

source ~/.zshrc
```

Skip the `~/.zshrc` step if it already loads every `*.sh` file in that directory.

Or, if you have this repo cloned, source it straight from the checkout:

```sh
echo 'source /path/to/LDE-cli-alias-antigravity/agy.sh' >> ~/.zshrc
```

For bash, use `~/.bashrc` in place of `~/.zshrc`.

### Installing with an AI agent

[`AGENTS.md`](AGENTS.md) contains step-by-step instructions for a coding agent (Claude Code,
Codex, Cursor, etc.) to install `agy.sh` into your `~/.zshrc`. The agent defaults to the shared
path above and asks for confirmation before downloading or editing anything.

## Update

Re-run the `curl` command above to overwrite the file with the latest version, then
`source ~/.zshrc` or open a new shell.

## Uninstall

Remove the `source` line from `~/.zshrc` and delete the file:

```sh
rm /Users/Shared/LDE/cli-aliases/agy.sh
```

## Verify

```sh
alias | grep -E '^ag'
ag --version
alias agp          # shows the plan flags
agq say ok
```

## License

[MIT](LICENSE)
