# Credit: https://github.com/nix-community/home-manager/issues/1341#issuecomment-1705731962
# That author wrote https://github.com/hraban/mac-app-util.
# Someone then rewrote that in bash, which I understand more than lisp:
# https://github.com/nix-community/home-manager/issues/1341#issuecomment-1870352014
# I have adapted parts of this for some reason, mostly to ensure I understand
# it, but might switch to one of these solutions one day.

fromDir="$HOME/Applications/Home Manager Apps"
toDir="$HOME/Applications/Home Manager Trampolines"
mkdir -p "$toDir"

(
  cd "$fromDir"
  for app in *.app; do
    /usr/bin/osacompile -o "$toDir/$app" -e "do shell script \"open '$fromDir/$app'\""

    # Just clobber the applet icon laid down by osacompile rather than do
    # surgery on the plist.
    # Apps can ship several .icns (e.g. Slack); use the one Info.plist names.
    icon=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIconFile" "$fromDir/$app/Contents/Info.plist" 2>/dev/null || true)
    icon="${icon%.icns}.icns"
    if [ "$icon" = ".icns" ] || [ ! -f "$fromDir/$app/Contents/Resources/$icon" ]; then
      icon=$(cd "$fromDir/$app/Contents/Resources" && ls *.icns 2>/dev/null | head -n1)
    fi
    if [ -n "$icon" ]; then
      cp "$fromDir/$app/Contents/Resources/$icon" "$toDir/$app/Contents/Resources/applet.icns"
    fi
  done
)

# cleanup
(
  cd "$toDir"
  for app in *.app; do
    if [ ! -d "$fromDir/$app" ]; then
      rm -rf "$toDir/$app"
    fi
  done
)
