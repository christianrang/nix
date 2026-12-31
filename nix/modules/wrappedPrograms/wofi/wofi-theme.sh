name=${1:?usage: wofi-theme <name>}
theme=$WOFI_CONFIG_DIR/themes/$name.css

if [ ! -f "$theme" ]; then
    echo "wofi-theme: unknown theme '$name'" >&2
    for f in "$WOFI_CONFIG_DIR"/themes/*.css; do
        basename "$f" .css
    done >&2
    exit 1
fi

dir=$HOME/.config/wofi
mkdir -p "$dir"
tmp=$(mktemp "$dir/style.css.XXXXXX")
cat "$theme" "$WOFI_CONFIG_DIR/style.css" >"$tmp"
chmod 644 "$tmp"
mv -f "$tmp" "$dir/style.css"
