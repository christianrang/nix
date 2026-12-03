{ ... }: {
  flake.modules.leaderKey = { pkgs, lib, config, ... }:
    let
      cfg = config.leaderKey;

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

      hmApps = "${config.home.homeDirectory}/Applications/Home Manager Apps";
      app = name: "${hmApps}/${name}.app";
    in
    {
      options.leaderKey.actions = lib.mkOption {
        type = lib.types.listOf lib.types.attrs;
        default = [ ];
        description = "Leader Key actions/groups; see the app's config.json schema.";
      };

      config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        home.packages = [ package ];

        home.file."Library/Application Support/Leader Key/config.json".text =
          builtins.toJSON {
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
          KeyboardShortcuts_navigate =
            builtins.toJSON { carbonKeyCode = 49; carbonModifiers = 2048; };
          # Window shows the current group's keys, like which-key.
          theme = "cheater";
          expandGroupsInCheatsheet = false;
        };

        # The app doesn't watch config.json, so nudge it if it's running.
        home.activation.reloadLeaderKey = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          if /usr/bin/pgrep -xq "Leader Key"; then
            run /usr/bin/open -g "leaderkey://config-reload"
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
                value = ''open -na "${app "Alacritty"}" --args -e /usr/bin/env zsh -ic "tmux new-session -s $USER || tmux a"'';
              }
              {
                key = "n";
                type = "application";
                label = "No tmux";
                value = app "Alacritty";
              }
            ];
          }
          {
            key = "m";
            type = "group";
            label = "Messaging";
            actions = [
              { key = "s"; type = "application"; label = "slack"; value = app "Slack"; }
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
            key = "p";
            type = "group";
            label = "Power";
            actions = [
              { key = "l"; type = "command"; label = "Lock"; value = "pmset displaysleepnow"; }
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
