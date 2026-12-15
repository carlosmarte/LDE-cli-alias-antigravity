# Antigravity (agy) shell shortcuts (zsh / bash). Source this file from ~/.zshrc or ~/.bashrc.

# ------------------------------------------------------------------------------
# Antigravity — Base Variables (export AGY_BIN before sourcing to override)
# ------------------------------------------------------------------------------
if [ -z "${AGY_BIN:-}" ]; then
  if [ -x "$HOME/.local/bin/agy" ]; then
    AGY_BIN="$HOME/.local/bin/agy"
  else
    AGY_BIN="agy"   # fall back to whatever is on PATH
  fi
fi

# Aliases below are single-quoted so the variable expands when the alias runs.
# That keeps argument boundaries intact, including paths that contain spaces.
# Nothing here redefines `agy` itself, so scripts and `agy <subcommand>` keep working.

# ------------------------------------------------------------------------------
# Core Shortcuts (Consistent Naming Matrix)
#   c  = -c / --continue (most recent conversation)
#   r  = -r / --resume   (by conversation id; agrf adds an fzf picker)
#   i  = -i / --prompt-interactive (seed an interactive session with a prompt)
#   p  = --mode plan
#   e  = --mode accept-edits
#   a  = --mode auto
#   y  = --dangerously-skip-permissions (YOLO)
#   s  = --sandbox (terminal restrictions enabled)
# ------------------------------------------------------------------------------
alias ag='"$AGY_BIN"'   # fresh session
alias agc='"$AGY_BIN" -c'   # continue the most recent conversation
alias agr='"$AGY_BIN" -r'   # resume by conversation id (required)
alias agi='"$AGY_BIN" -i'   # interactive session seeded with a prompt

# Execution Modes
alias agp='"$AGY_BIN" --mode plan --effort xhigh'   # high-effort planning
alias age='"$AGY_BIN" --mode accept-edits'   # fresh session, edits auto-accepted
alias aga='"$AGY_BIN" --mode auto'   # fresh session in auto mode
alias agac='"$AGY_BIN" --mode auto -c'   # auto mode, continue

# Bypass Permissions (YOLO)
alias agy!='"$AGY_BIN" --dangerously-skip-permissions'   # YOLO fresh (same as agyy)
alias agyy='"$AGY_BIN" --dangerously-skip-permissions'   # YOLO fresh
alias agyyc='"$AGY_BIN" --dangerously-skip-permissions -c'   # YOLO continue
alias agyyr='"$AGY_BIN" --dangerously-skip-permissions -r'   # YOLO resume by id
alias agyyi='"$AGY_BIN" --dangerously-skip-permissions -i'   # YOLO seeded with a prompt

# Sandboxed YOLO (auto-approve inside the terminal sandbox)
alias agys='"$AGY_BIN" --sandbox --dangerously-skip-permissions'   # sandboxed YOLO fresh
alias agysc='"$AGY_BIN" --sandbox --dangerously-skip-permissions -c'   # sandboxed YOLO continue
alias agysi='"$AGY_BIN" --sandbox --dangerously-skip-permissions -i'   # sandboxed YOLO seeded with a prompt

# ------------------------------------------------------------------------------
# High-Effort / Max Reasoning & Remote Workflows
# ------------------------------------------------------------------------------
alias agmax='"$AGY_BIN" --effort max'   # max effort fresh
alias agmaxy='"$AGY_BIN" --effort max --dangerously-skip-permissions'   # max effort YOLO fresh
alias agmaxyc='"$AGY_BIN" --effort max --dangerously-skip-permissions -c'   # max effort YOLO continue

# Remote agents and web/mobile Remote Control
alias agrem='"$AGY_BIN" --remote-agent'   # run conversations on remote agents
alias agremy='"$AGY_BIN" --remote-agent --dangerously-skip-permissions'   # remote agents, YOLO
alias agrc='"$AGY_BIN" --remote-control'   # session with a remote connection on start up
alias agrcd='"$AGY_BIN" remote-control'   # remote-control daemon: agrcd start | status | stop

# ------------------------------------------------------------------------------
# Subcommand & Inspection Helpers
# ------------------------------------------------------------------------------
alias agls='"$AGY_BIN" conversations list'   # list saved conversations and disk usage
alias agclean='"$AGY_BIN" conversations clean'   # delete old or specific conversations
alias agcompact='"$AGY_BIN" conversations compact'   # shrink idle conversations (keeps backups)
alias agmodels='"$AGY_BIN" models'   # list available models
alias agagents='"$AGY_BIN" agents'   # list available agents
alias agmcp='"$AGY_BIN" mcp'   # manage MCP servers
alias agstat='"$AGY_BIN" usage'   # account quota usage
alias agup='"$AGY_BIN" update && "$AGY_BIN" changelog'   # update the CLI, then show the changelog

# ------------------------------------------------------------------------------
# Smart Functions (Handle edge cases aliases cannot)
# ------------------------------------------------------------------------------
# Drop same-named aliases from other alias files, or the definitions below fail to parse.
unalias agsc agysc! agrf agq agqd agd 2>/dev/null

# Smart Continue: continues the most recent conversation, or starts fresh if that fails
agsc() {
  "$AGY_BIN" -c "$@" 2>/dev/null || "$AGY_BIN" "$@"
}

# Smart YOLO Continue: continues with permissions bypassed, or starts fresh
agysc!() {
  "$AGY_BIN" --dangerously-skip-permissions -c "$@" 2>/dev/null \
    || "$AGY_BIN" --dangerously-skip-permissions "$@"
}

# Fuzzy resume picker: agy -r needs an id, so pick one from `conversations list` with fzf.
# Without fzf it prints the list instead.
agrf() {
  local cid
  if command -v fzf >/dev/null 2>&1; then
    cid=$("$AGY_BIN" conversations list --sort age --limit 0 2>/dev/null \
      | fzf --height=40% --reverse --header="Select agy conversation to resume" \
      | awk '{print $1}')
    if [ -n "$cid" ]; then
      "$AGY_BIN" -r "$cid" "$@"
    fi
  else
    "$AGY_BIN" conversations list --sort age
    printf '\nUsage: agr <conversation-id> (install fzf for an interactive picker)\n'
  fi
}

# Quick one-shot headless query: low effort, no slash/skill expansion, 60s timeout.
# All arguments are joined into the prompt, so quotes are optional.
agq() {
  "$AGY_BIN" --effort low --disable-slash-commands --print-timeout 60s -p "$*"
}

# Deep one-shot headless query: xhigh effort, permissions bypassed so tools run unprompted
agqd() {
  "$AGY_BIN" --effort xhigh --dangerously-skip-permissions -p "$*"
}

# Debug session: writes the CLI log to a timestamped file and prints its path
agd() {
  local logfile
  logfile="${TMPDIR:-/tmp}"
  logfile="${logfile%/}/agy-debug-$(date +%Y%m%d-%H%M%S).log"
  echo "Logging agy session to: $logfile"
  "$AGY_BIN" --log-file "$logfile" "$@"
}
