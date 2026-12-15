hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = "1.5",
})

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

local function enableLaptopPanel()
    hl.monitor({ output = "eDP-1", disabled = false, mode = "preferred", position = "auto", scale = "1.5" })
end

hl.bind("ALT + O", enableLaptopPanel)
hl.bind("switch:off:Lid Switch", enableLaptopPanel, { locked = true })
hl.bind("switch:on:Lid Switch", function()
    if #hl.get_monitors() > 1 then
        hl.monitor({ output = "eDP-1", disabled = true })
    else
        hl.exec_cmd("hyprlock")
    end
end, { locked = true })
