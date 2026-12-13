local unlocked = false

function private_open()
  unlocked = true
  local ws = hl.get_active_special_workspace()
  if not (ws and ws.name == "special:private") then
    hl.dispatch(hl.dsp.workspace.toggle_special("private"))
  end
end

hl.bind("SUPER + P", function()
  local ws = hl.get_active_special_workspace()
  if ws and ws.name == "special:private" then
    hl.dispatch(hl.dsp.workspace.toggle_special("private"))
  else
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/private-unlock.sh")
  end
end)

-- kick out anything that got here without the password
hl.on("workspace.special_active", function(ws)
  if ws and ws.name == "special:private" then
    if not unlocked then
      hl.dispatch(hl.dsp.workspace.toggle_special("private"))
    end
  else
    unlocked = false -- leaving re-locks it
  end
end)

hl.bind("SUPER + SHIFT + P", hl.dsp.window.move({ workspace = "special:private" }))

