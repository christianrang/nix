-- Built-in laptop panel
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = "1.5",
})

-- External 4K displays
hl.monitor({
    output   = "desc:XXX HDMI 0x00000067",
    mode     = "3840x2160@60",
    position = "auto",
    scale    = "1.6",
    bitdepth = 10,
})

hl.monitor({
    output   = "desc:XXX HDMI 0x00000082",
    mode     = "preferred",
    position = "auto",
    scale    = "1.6",
    bitdepth = 10,
})
