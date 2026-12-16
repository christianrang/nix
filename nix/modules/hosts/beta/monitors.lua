hl.monitor({
    output        = "desc:Samsung Electric Company Odyssey G60SD HNAX603705",
    mode          = "2560x1440@360",
    position      = "0x0",
    scale         = "1",
    bitdepth      = 10,
    cm            = "hdr",
    sdrbrightness = 1.2,
    sdrsaturation = 1.1,
})

hl.monitor({
    output   = "desc:XXX HDMI 0x00000067",
    mode     = "2560x1440@60",
    position = "auto-left",
    scale    = "1",
})

hl.workspace_rule({
    monitor    = "desc:XXX HDMI 0x00000067",
    workspace  = "10",
    default    = true,
    persistent = true,
})

local main_workspaces = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }

for i, ws in ipairs(main_workspaces) do
    hl.workspace_rule({
        monitor   = "desc:Samsung Electric Company Odyssey G60SD HNAX603705",
        workspace = tostring(ws),
        default   = (i == 1),
    })
end
