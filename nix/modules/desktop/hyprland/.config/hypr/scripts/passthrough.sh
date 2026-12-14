#!/usr/bin/env bash

class=$(hyprctl activewindow -j | jq -r '.class')
title=$(hyprctl activewindow -j | jq -r '.title')

target_class="brave-10.10.120.100__-Default"
target_title="^GLKVM*"

shortcut=$1
default_command=$2

if [[ "$class" =~ ^$target_class$ && "$title" =~ $target_title ]]; then
    # hyprctl dispatch sendshortcut "SUPER, SPACE, class:^($target_class)$"
    hyprctl dispatch sendshortcut $shortcut
else
    $default_command
fi
