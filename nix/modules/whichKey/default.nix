{ lib, ... }:
let
  inherit (lib) mkOption types;

  entryType = types.submodule {
    options = {
      desc = mkOption {
        type = types.str;
        description = "Label shown next to the key.";
      };
      cmd = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Command to run. Leave null for a group.";
      };
      keepOpen = mkOption {
        type = types.bool;
        default = false;
        description = "Keep the menu open after the command runs.";
      };
      order = mkOption {
        type = types.int;
        default = 1000;
        description = "Entries are sorted by order, then by key.";
      };
      submenu = mkOption {
        type = types.attrsOf entryType;
        default = { };
        description = "Entries of this group, by key.";
      };
    };
  };
in
{
  flake.modules.whichKey =
    { config, ... }:
    let
      cfg = config.custom.whichKey;

      sorted =
        entries:
        lib.sort (
          a: b: if a.value.order != b.value.order then a.value.order < b.value.order else a.name < b.name
        ) (lib.attrsToList entries);

      hasCommand = entry: entry.cmd != null || lib.any hasCommand (lib.attrValues entry.submenu);
      shown = entries: lib.filter (e: hasCommand e.value) (sorted entries);

      toEntry =
        { name, value }:
        {
          key = name;
          inherit (value) desc;
        }
        // (
          if value.cmd != null then
            { inherit (value) cmd; } // lib.optionalAttrs value.keepOpen { keep_open = true; }
          else
            { submenu = map toEntry (shown value.submenu); }
        );

      problems =
        path: entries:
        lib.concatMap (
          key:
          let
            entry = entries.${key};
            here = path ++ [ key ];
            name = lib.concatStringsSep " " here;
          in
          [
            {
              assertion = entry.desc != "" && !(entry.cmd != null && entry.submenu != { });
              message = "wlr-which-key: '${name}' needs a description and can't have both a command and a submenu";
            }
          ]
          ++ problems here entry.submenu
        ) (lib.attrNames entries);
    in
    {
      options.custom.whichKey = {
        menu = mkOption {
          type = types.attrsOf entryType;
          default = { };
          description = ''
            The which-key menu as a tree. The attribute name is the key to
            press, and submenu holds the entries of a group. Two modules that
            use the same key in the same group with different values fail the
            build.
          '';
        };
        rendered = mkOption {
          type = types.listOf types.attrs;
          readOnly = true;
          internal = true;
          description = "The menu in the shape wlr-which-key reads.";
        };
      };

      config = {
        custom.whichKey = {
          rendered = map toEntry (shown cfg.menu);

          menu = {
            l = {
              desc = "lights";
              order = 10;
            };
            t = {
              desc = "Terminal";
              order = 20;
            };
            m = {
              desc = "Messaging";
              order = 30;
            };
            b = {
              desc = "Browser";
              order = 40;
            };
            d = {
              desc = "Dev";
              order = 50;
            };
            p = {
              desc = "Power";
              order = 60;
            };
            o = {
              desc = "obsidian";
              order = 70;
            };
            g = {
              desc = "Games";
              order = 85;
            };
            n = {
              desc = "networking";
              order = 90;
            };
            s = {
              desc = "Night mode";
              order = 100;
            };
            N = {
              desc = "noctalia";
              order = 110;
            };
          };
        };

        assertions = problems [ ] cfg.menu;
      };
    };
}
