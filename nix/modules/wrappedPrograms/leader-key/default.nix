{ self, ... }: {
  flake.modules.leaderKey =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.leaderKey;
      terminal = config.custom.terminal;

      package = pkgs.stdenvNoCC.mkDerivation rec {
        pname = "leader-key";
        version = "1.17.3";
        src = pkgs.fetchurl {
          url = "https://github.com/mikker/LeaderKey/releases/download/v${version}/Leader.Key.app.zip";
          hash = "sha256-B/q+70oHBLdWjzIzibUJ0/9fed9vi1nyer7BF0iGNG8=";
        };
        nativeBuildInputs = [ pkgs.unzip ];
        sourceRoot = ".";
        installPhase = ''
          mkdir -p $out/Applications
          cp -r "Leader Key.app" $out/Applications/
        '';
        meta.platforms = lib.platforms.darwin;
      };

      inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) gclone gprs greview;

      hmApps = "${config.home.homeDirectory}/Applications/Home Manager Apps";
      app = name: "${hmApps}/${name}.app";

      # rig is installed via `go install`, not nix.
      rigOpen = pkgs.writeShellApplication {
        name = "rig-open";
        runtimeInputs = [
          pkgs.choose-gui
          pkgs.gawk
        ];
        text = ''
          export PATH="$HOME/progdev/go/bin:$PATH"
          # Bare <slug>.localhost hosts are each worktree's primary service.
          # choose exits 1 on cancel, which Leader Key reports as a failure.
          choice=$(rig routes \
            | awk 'NR>1 && $3=="up" && $1 ~ /^https:\/\/[^.]+\.localhost$/ {print $4 "/" $5 "  " $1}' \
            | choose -p "rig worktree") || exit 0
          open -a "${app "Brave Browser"}" "$(awk '{print $NF}' <<<"$choice")"
        '';
      };

      rigStart = pkgs.writeShellApplication {
        name = "rig-start";
        runtimeInputs = [
          pkgs.choose-gui
          pkgs.gawk
          pkgs.fd
          pkgs.jq
        ];
        text = ''
          BRAVE="${app "Brave Browser"}"
        ''
        + builtins.readFile ./rig-start.sh;
      };

      rigKill = pkgs.writeShellApplication {
        name = "rig-kill";
        runtimeInputs = [
          pkgs.choose-gui
          pkgs.gawk
          pkgs.fd
          pkgs.jq
        ];
        text = builtins.readFile ./rig-kill.sh;
      };
    in
    {
      options.leaderKey.actions = lib.mkOption {
        type = lib.types.listOf lib.types.attrs;
        default = [ ];
        description = "Leader Key actions/groups; see the app's config.json schema.";
      };

      config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        home.packages = [ package ];

        home.file."Library/Application Support/Leader Key/config.json".text = builtins.toJSON {
          type = "group";
          actions = cfg.actions;
        };

        # Launching via a leaderkey:// URL crashes the app (URL handled before
        # its controller exists), so keep it running and use its own hotkey.
        launchd.agents.leader-key = {
          enable = true;
          config = {
            ProgramArguments = [ "${app "Leader Key"}/Contents/MacOS/Leader Key" ];
            RunAtLoad = true;
            KeepAlive = true;
            ProcessType = "Interactive";
          };
        };

        # alt-space; carbon modifier optionKey = 2048, space keycode = 49.
        targets.darwin.defaults."com.brnbw.Leader-Key" = {
          KeyboardShortcuts_navigate = builtins.toJSON {
            carbonKeyCode = 49;
            carbonModifiers = 2048;
          };
          # Window shows the current group's keys, like which-key.
          theme = "cheater";
          expandGroupsInCheatsheet = false;
        };

        # The app doesn't watch config.json and its reload URL is unreliable.
        home.activation.restartLeaderKey = lib.hm.dag.entryAfter [ "linkGeneration" "setupLaunchAgents" ] ''
          if /bin/launchctl print "gui/$(id -u)/org.nix-community.home.leader-key" &>/dev/null; then
            run /bin/launchctl kickstart -k "gui/$(id -u)/org.nix-community.home.leader-key"
          fi
        '';

        leaderKey.actions = [
          {
            key = "l";
            type = "group";
            label = "lights";
            actions = [
              {
                key = "s";
                type = "group";
                label = "scenes";
                actions = [
                  {
                    key = "h";
                    type = "command";
                    label = "high";
                    value = "${pkgs.openhue-cli}/bin/openhue set scene High";
                  }
                ];
              }
            ];
          }
          {
            key = "t";
            type = "group";
            label = "Terminal";
            actions = [
              {
                key = "t";
                type = "command";
                label = "tmux";
                value = "${
                  terminal.runApp { cmd = ''/usr/bin/env zsh -ic "tmux new-session -s $USER || tmux a"''; }
                } >/dev/null 2>&1 </dev/null &";
              }
              {
                key = "n";
                type = "command";
                label = "No tmux";
                value = "${lib.getExe terminal} >/dev/null 2>&1 </dev/null &";
              }
            ];
          }
          {
            key = "m";
            type = "group";
            label = "Messaging";
            actions = [
              {
                key = "s";
                type = "application";
                label = "slack";
                value = app "Slack";
              }
            ];
          }
          {
            key = "o";
            type = "application";
            label = "Obsidian";
            value = app "Obsidian";
          }
          {
            key = "b";
            type = "group";
            label = "Browser";
            actions = [
              {
                key = "n";
                type = "command";
                label = "New Window";
                value = ''open -na "${app "Brave Browser"}" --args --new-window'';
              }
              {
                key = "p";
                type = "command";
                label = "New Incognito";
                value = ''open -na "${app "Brave Browser"}" --args --incognito'';
              }
            ];
          }
          {
            key = "d";
            type = "group";
            label = "Dev";
            actions = [
              {
                key = "r";
                type = "group";
                label = "rig";
                actions = [
                  {
                    key = "f";
                    type = "command";
                    label = "Open frontend";
                    value = "${rigOpen}/bin/rig-open";
                  }
                  {
                    key = "s";
                    type = "command";
                    label = "Start and open";
                    value = "${rigStart}/bin/rig-start";
                  }
                  {
                    key = "k";
                    type = "command";
                    label = "Kill";
                    value = "${rigKill}/bin/rig-kill";
                  }
                ];
              }
              {
                key = "g";
                type = "group";
                label = "git";
                actions = [
                  {
                    key = "c";
                    type = "command";
                    label = "Clone";
                    # Login shell for PATH, since Leader Key runs commands with a bare one.
                    value = ''/bin/zsh -lic "${lib.getExe gclone} -f choose" </dev/null'';
                  }
                  {
                    key = "r";
                    type = "command";
                    label = "Review PR";
                    value = ''/bin/zsh -lic "${lib.getExe greview} -f choose" </dev/null'';
                  }
                  {
                    key = "p";
                    type = "command";
                    label = "My PRs";
                    # AeroSpace floats windows titled gprs.
                    value = "${
                      terminal.runApp {
                        cmd = lib.getExe gprs;
                        title = "gprs";
                      }
                    } >/dev/null 2>&1 </dev/null &";
                  }
                  {
                    key = "m";
                    type = "command";
                    label = "My review requests";
                    value = ''/bin/zsh -lic "${lib.getExe greview} -q -f choose" </dev/null'';
                  }
                ];
              }
            ];
          }
          {
            key = "p";
            type = "group";
            label = "Power";
            actions = [
              {
                key = "l";
                type = "command";
                label = "Lock";
                value = "pmset displaysleepnow";
              }
              {
                key = "s";
                type = "command";
                label = "Shutdown";
                value = ''osascript -e 'tell app "System Events" to shut down' '';
              }
              {
                key = "r";
                type = "command";
                label = "Reboot";
                value = ''osascript -e 'tell app "System Events" to restart' '';
              }
            ];
          }
        ];
      };
    };
}
