hl.window_rule({
    name = "steam-games-workspace",
    match = { class = "^steam_app_\\d+$" },
    workspace = "7 silent",
    fullscreen = true,
})

hl.window_rule({
    name = "steam-games-tearing",
    match = { class = "^steam_app_\\d+$" },
    immediate = true,
})

hl.window_rule({
    name = "competitive-games-tearing",
    match = { class = "^(cs2|gamescope)$" },
    immediate = true,
})

hl.window_rule({
    name = "steam-popups-float",
    match = {
        class = "^(steam)$",
        title = "^(Friends List|Steam Settings)$",
    },
    float = true,
})
