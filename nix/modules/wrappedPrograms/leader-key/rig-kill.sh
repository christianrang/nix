PATH="$(/bin/zsh -lic 'print -r -- $PATH' 2>/dev/null </dev/null | tail -1):$PATH"
export PATH

base="$HOME/progdev/jj/github.com"
log="$HOME/Library/Logs/rig-kill.log"
: >"$log"

notify() {
    osascript -e "display notification \"$2\" with title \"rig\" subtitle \"$1\""
}

running() {
    fd -H --max-depth 4 --exclude worktrees --exclude reviews '^rig\.toml$' "$base" -x dirname \
        | while read -r repo; do
            rel=${repo#"$base/"}
            (cd "$repo" && rig list --json) \
                | jq -r --arg r "$rel" '.[]? | select(any(.services[]; .status == "up")) | "\($r)  \(.branch)"'
        done
}

# choose exits 1 on cancel, which Leader Key reports as a failure.
choice=$(running | choose -p "rig down") || exit 0

repo="$base/$(awk '{print $1}' <<<"$choice")"
branch=$(awk '{print $NF}' <<<"$choice")

if (cd "$repo" && rig down "$branch") >>"$log" 2>&1; then
    notify "$branch" "Stopped"
else
    notify "$branch" "rig down failed, see $log"
    exit 1
fi
