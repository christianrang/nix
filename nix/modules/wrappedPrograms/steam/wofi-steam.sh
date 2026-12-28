root="$HOME/.local/share/Steam"

# Every Steam library folder, including ones on other drives
libraries=$(awk -F'"' '$2 == "path" { print $4 }' "$root/steamapps/libraryfolders.vdf")

# One "name<TAB>appid" line per installed game
games=$(
  while IFS= read -r library; do
    for manifest in "$library"/steamapps/appmanifest_*.acf; do
      [ -e "$manifest" ] || continue
      awk -F'"' '
        $2 == "appid" { id = $4 }
        $2 == "name"  { name = $4 }
        END { if (name !~ /^(Proton|Steam Linux Runtime|Steamworks)/) print name "\t" id }
      ' "$manifest"
    done
  done <<< "$libraries" | sort -fu
)

choice=$(wofi --dmenu --insensitive --prompt "Steam" <<< "$(cut -f1 <<< "$games")") || exit 0
[ -n "$choice" ] || exit 0

# Look up the ID for the chosen name
id=$(CHOICE="$choice" awk -F'\t' '$1 == ENVIRON["CHOICE"] { print $2; exit }' <<< "$games")
[ -n "$id" ] || exit 0
exec steam "steam://rungameid/$id"
