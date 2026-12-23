local M = {}

M.kvm_class = "brave-10.10.120.30__-Default"

local mainMod = "ALT"

hl.bind("SUPER + Escape", hl.dsp.submap("passthrough"))
hl.define_submap("passthrough", function()
    for i = 1, 10 do
        local key = tostring(i % 10)
        hl.bind(mainMod .. " + " .. key,
            hl.dsp.send_shortcut({ mods = "ALT", key = key, window = "class:^(" .. M.kvm_class .. ")$" }),
            { repeating = true })
    end
    hl.bind("SUPER + Escape", hl.dsp.submap("reset"))
end)

return M
