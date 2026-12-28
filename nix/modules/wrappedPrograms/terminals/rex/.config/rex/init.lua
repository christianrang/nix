-- Ported from ~/.config/tmux/tmux.conf; prefix is ctrl+b.
local HOME = os.getenv("HOME")
local SHELL = "com.superlogical.terminal.shell"
local TERMINAL = "com.superlogical.terminal"

-- The app-launched server has launchd's PATH, so point rex.exec at the nix profile.
local PATH = table.concat({
  HOME .. "/.nix-profile/bin",
  "/nix/var/nix/profiles/default/bin",
  "/opt/homebrew/bin",
  "/usr/local/bin",
  "/usr/bin",
  "/bin",
}, ":")

local function run(argv, cwd)
  local r, err = rex.exec(argv, { cwd = cwd, env = { PATH = PATH }, timeout = 20 })
  if r == nil then error(err, 0) end
  return r
end

local function lines(s)
  local out = {}
  for l in s:gmatch("[^\n]+") do out[#out + 1] = l end
  return out
end

local function basename(p)
  return (p:gsub("/+$", ""):match("([^/]+)$"))
end

local function pick(title, items)
  local id, why = rex.ui.pick{ title = title, items = items }
  if id == nil and why ~= "cancelled" then error("picker: " .. tostring(why), 0) end
  return id
end

-- pwd comes back as a file://host/path URL.
local function block_cwd(ctx)
  if not ctx.block_id then return nil end
  local r = rex.block.call(TERMINAL, "pwd", { block_id = ctx.block_id })
  if not r or not r.pwd then return nil end
  local path = r.pwd:gsub("^file://[^/]*", "")
  return (path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local function shell_block(opts)
  return rex.layout.block{ flavor = SHELL, options = opts or {} }
end

local function open_session(label, dir)
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  local id
  for _, s in ipairs(list.sessions or {}) do
    if s.label == label then id = s.session_id end
  end
  if id == nil then
    local created, cerr = rex.call("session.create", {
      label = label,
      initial_windows = { { layout = shell_block{ cwd = dir } } },
    })
    if created == nil then error(cerr, 0) end
    id = created.session_id
  end
  rex.client.queue("session.select", { session_id = id })
end

-- Labels come from sessionizer-pick so they match sessions the shell script opens.
local function session_name(dir, kind, value)
  local argv = { HOME .. "/.bin/sessionizer-pick", "--name", dir }
  if kind then argv[#argv + 1] = "--" .. kind; argv[#argv + 1] = value end
  local r = run(argv)
  if not r.ok then error("sessionizer-pick: " .. r.stderr, 0) end
  return (r.stdout:gsub("\n$", ""))
end

-- Same flow as ~/.bin/sessionizer, using the command palette instead of fzf.
local function project_items()
  local items, seen = {}, {}
  local function add(source, base, filter)
    local r = run({ "fd", "--type", "d", "--exact-depth=3", "--base-directory", base })
    for _, rel in ipairs(lines(r.stdout)) do
      local key = rel:gsub("%.git/$", "/")
      if (not filter or filter(rel)) and not seen[key] then
        seen[key] = true
        items[#items + 1] = { id = base .. "/" .. rel, title = rel, detail = source }
      end
    end
  end
  add("jj", HOME .. "/progdev/jj")
  add("git", HOME .. "/progdev", function(rel)
    return not (rel:match("^jj") or rel:match("^go"))
  end)
  return items
end

local function pick_git_worktree(dir)
  local name = session_name(dir)
  local r = run({ "git", "worktree", "list" }, dir)
  if not r.ok then return dir, name end
  local items = {}
  for _, l in ipairs(lines(r.stdout)) do
    local path = l:match("^(%S+)")
    if not l:match("%(bare%)") then
      items[#items + 1] = { id = path, title = l:match("%[(.-)%]") or basename(path), subtitle = path }
    end
  end
  if #items == 0 or (#items == 1 and items[1].id .. "/" == dir) then return dir, name end
  local path = pick("Worktree", items)
  if path == nil then return nil end
  for _, it in ipairs(items) do
    if it.id == path then return path, session_name(dir, "worktree", it.title) end
  end
end

local function pick_jj_workspace(dir)
  local name = session_name(dir)
  local repo = dir
  if not run({ "jj", "-R", repo, "root", "--ignore-working-copy" }).ok then
    repo = dir .. "/" .. basename(dir)
  end
  local r = run({ "jj", "-R", repo, "workspace", "list", "--ignore-working-copy",
    "-T", 'name ++ "\t" ++ self.root() ++ "\n"' })
  local items = {}
  for _, l in ipairs(lines(r.stdout)) do
    local ws, root = l:match("^(.-)\t(.*)$")
    if ws then items[#items + 1] = { id = ws, title = ws, subtitle = root, root = root } end
  end
  if #items <= 1 then return dir, name end
  local ws = pick("Workspace", items)
  if ws == nil then return nil end
  for _, it in ipairs(items) do
    if it.id == ws then return it.root, session_name(dir, "workspace", ws) end
  end
end

rex.action{
  name = "sessionizer",
  title = "Sessionizer",
  args = { dir = "string?", name = "string?" },
  run = function(ctx, args)
    local dir, name = args.dir, args.name
    if dir == nil then
      dir = pick("Project", project_items())
      if dir == nil then return end
      if dir:find(HOME .. "/progdev/jj/", 1, true) == 1 then
        dir, name = pick_jj_workspace(dir)
      else
        dir, name = pick_git_worktree(dir)
      end
      if dir == nil then return end
    end
    open_session(name or session_name(dir), dir)
  end,
}

rex.action{
  name = "split_here",
  title = "Split Pane in Current Directory",
  args = { direction = "string" },
  run = function(ctx, args)
    local _, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = args.direction,
      side = "after",
      focus = true,
      layout = shell_block{ cwd = block_cwd(ctx) },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.action{
  name = "tab_run",
  title = "New Tab",
  args = { command = "array?", here = "boolean?" },
  run = function(ctx, args)
    local _, err = rex.session.new_window{
      layout = shell_block{
        command = args.command,
        interactive = args.command and true or nil,
        cwd = args.here and block_cwd(ctx) or nil,
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

-- tmux's select-window -l: client.navigate.back would also cross sessions.
rex.action{
  name = "last_tab",
  title = "Last Tab in Session",
  run = function(ctx, args)
    local view, err = rex.session.view{}
    if view == nil then error(err, 0) end
    local _, rerr = rex.call("focus_history.reverse", {
      session_id = ctx.session_id,
      not_window_id = view.active_window_id,
    })
    if rerr ~= nil then error(rerr, 0) end
  end,
}

rex.action{
  name = "send_key_prompt",
  title = "Send Key to Pane…",
  run = function(ctx, args)
    local key = rex.ui.input{ title = "Key to send", placeholder = "ctrl+o" }
    if key and key ~= "" then rex.client.queue("pane.send_key", { key = key }) end
  end,
}

local P = "ctrl+b>"
local function bind(key, action, args) rex.bind(P .. key, action, args) end

bind("ctrl+b", "pane.send_key", { key = "ctrl+b" })

bind("h", "pane.focus.left")
bind("j", "pane.focus.down")
bind("k", "pane.focus.up")
bind("l", "pane.focus.right")

bind("b", "last_tab")
bind("f", "pane.send_key", { key = "ctrl+f" })

bind("shift+'", "split_here", { direction = "vertical" })
bind("shift+5", "split_here", { direction = "horizontal" })
bind("c", "tab_run", { here = true })
bind("u", "pane.new_floating")

bind("m", "sessionizer", { dir = HOME })
bind("shift+m", "sessionizer", { dir = HOME .. "/.config" })
bind("shift+n", "sessionizer", { dir = HOME .. "/vaults" })
bind("ctrl+f", "sessionizer")

bind("shift+k", "tab_run", { command = { HOME .. "/.bin/gclone" } })
bind("ctrl+g", "tab_run", { command = { HOME .. "/.bin/gclone" } })
bind("e", "tab_run", { command = { "sh", "-c", 'exec "${EDITOR:-nvim}"' } })
bind("ctrl+e", "tab_run", { command = { "sh", "-c", 'exec "${EDITOR:-nvim}"' } })

rex.bind("ctrl+a", "send_key_prompt")

-- tmux defaults that are muscle memory.
bind("[", "pane.copy_mode.enter")
bind("]", "pane.paste")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
for i = 1, 9 do bind(tostring(i), "client.tab.goto", { index = i }) end
bind("x", "client.close")
bind("z", "pane.zoom")
bind("o", "pane.focus_next")
bind("s", "session.switch")
bind("shift+9", "session.previous")
bind("shift+0", "session.next")
bind(",", "client.tab.rename")
bind("shift+4", "session.rename")
bind("shift+;", "client.palette.toggle")
