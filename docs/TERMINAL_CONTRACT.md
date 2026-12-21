# Terminal Package Interface Contract

Any terminal package exported by this flake (e.g., `self.packages.${system}.ghostty` or a shared `custom.terminal` option) must implement the `passthru` interface below so downstream modules (`wlr-which-key`, Hyprland keybindings, TUI wrappers) never hardcode terminal-specific CLI flags.

---

## 1. Required Package Interface (`passthru`)

Every wrapped terminal derivation **must** expose:

1. **`meta.mainProgram`**: Set to the binary name inside `$out/bin/` so `lib.getExe terminal` resolves cleanly.
2. **`passthru.runApp`**: A function taking an attribute set and returning a single shell command string (`String`).
3. **`passthru.wrapApp`**: A function taking an attribute set and returning a standalone executable derivation (`Package`) built with `pkgs.writeShellApplication`.

### Argument Schema (`runApp` & `wrapApp`)

| Parameter | Type | Default | Required | Contract / Behavior |
| :--- | :--- | :--- | :--- | :--- |
| `cmd` | `String` | — | **Yes** | Command (and args) to execute inside the terminal. |
| `title` | `String \| null` | `null` | No | Sets the window title if supported; ignore safely if unsupported. |
| `class` | `String \| null` | `null` | No | Sets the Wayland `app_id` / X11 class for window rules. |
| `workingDir` | `Path \| String \| null` | `null` | No | Sets the initial working directory. |
| `keepOpen` | `Bool` | `false` | No | If `true`, keeps the terminal window open after `cmd` exits (used for status commands like `tailscale status`). |
| `name` | `String` | — | **`wrapApp` only** | Name of the generated wrapper derivation/binary. |
| `runtimeInputs` | `[ Package ]` | `[ ]` | **`wrapApp` only** | Extra packages added to `PATH` inside the generated wrapper script. |

---

## 2. Selecting The Terminal

Home Manager modules read the terminal from the `custom.terminal` option (defined in `nix/modules/terminal`, imported by the `shell` module). It defaults to `packages.terminal`, which is `ghostty` on Linux and `alacritty` on macOS. Setting `custom.terminal` changes the terminal for Hyprland, wlr-which-key, Leader Key and `greview-terminal` at once.

Flake outputs that have no Home Manager config (`perSystem`) use `self'.packages.terminal`.

## 3. How Downstream Modules Consume It

Never reference `ghostty`, `kitty`, or `alacritty` directly in other modules. Always use the contract:

```nix
let
  terminal = config.custom.terminal;
in
{
  # 1. Plain terminal launch
  defaultTermCmd = lib.getExe terminal;

  # 2. Inline command string (wlr-which-key, Hyprland binds, scripts)
  statusCmd = terminal.runApp {
    keepOpen = true;
    cmd = "/usr/bin/env zsh -c \"tailscale status\"";
  };

  # 3. Standalone launcher derivation with dependencies bundled
  wifituiPkg = terminal.wrapApp {
    name = "wifitui-gui";
    cmd = "wifitui";
    class = "com.custom.wifitui";
    runtimeInputs = [ self.packages.\${pkgs.stdenv.hostPlatform.system}.wifitui ];
  };
}

