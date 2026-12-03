# Leader Key runs commands with a bare PATH; services need the login shell's.
PATH="$(/bin/zsh -lic 'print -r -- $PATH' 2>/dev/null </dev/null | tail -1):$PATH"
export PATH

base="$HOME/progdev/jj/github.com"
log="$HOME/Library/Logs/rig-start.log"
: >"$log"

notify() {
    osascript -e "display notification \"$2\" with title \"rig\" subtitle \"$1\""
}

candidates() {
    fd -H --max-depth 4 --exclude worktrees --exclude reviews '^rig\.toml$' "$base" -x dirname \
        | while read -r repo; do
            rel=${repo#"$base/"}
            {
                (cd "$repo" && rig list --json | jq -r '.[]?.branch')
                jj -R "$repo" bookmark list --ignore-working-copy -r 'mutable()' -T 'if(!remote, name ++ "\n")'
                # greview workspaces sit on someone else's branch@origin with no local bookmark.
                reviews=$(jj -R "$repo" workspace list --ignore-working-copy -T 'name ++ "\t" ++ self.root() ++ "\n"' \
                    | awk -F'\t' '$2 ~ /\/reviews\// {printf "%s\"%s\"@", (n++ ? "|" : ""), $1}')
                if [ -n "$reviews" ]; then
                    jj -R "$repo" log --ignore-working-copy --no-graph \
                        -r "remote_bookmarks(remote=exact:\"origin\") & ::($reviews) ~ ::trunk()" \
                        -T 'remote_bookmarks.filter(|b| b.remote() == "origin").map(|b| b.name() ++ "\n").join("")'
                fi
            } | sort -u | awk -v r="$rel" '{print r "  " $0}'
        done
}

# choose exits 1 on cancel, which Leader Key reports as a failure.
choice=$(candidates | choose -p "rig up") || exit 0

repo="$base/$(awk '{print $1}' <<<"$choice")"
branch=$(awk '{print $NF}' <<<"$choice")

# rig would otherwise branch a remote-only (review) branch fresh off base.
if [ -z "$(jj -R "$repo" bookmark list --ignore-working-copy -T 'if(!remote, name)' "exact:$branch")" ]; then
    jj -R "$repo" bookmark track "$branch@origin" >>"$log" 2>&1
fi

# Project tools like pnpm come from devbox, which may sit above the repo.
dir=$repo
while [ "$dir" != "$base" ] && [ "$dir" != / ]; do
    if [ -f "$dir/devbox.json" ]; then
        eval "$(devbox shellenv --config "$dir")"
        break
    fi
    dir=$(dirname "$dir")
done

notify "$branch" "Starting…"
if ! (cd "$repo" && rig up "$branch") >>"$log" 2>&1; then
    notify "$branch" "rig up failed, see $log"
    exit 1
fi

url=$(cd "$repo" && rig get "$branch")
open -a "$BRAVE" "$url"
