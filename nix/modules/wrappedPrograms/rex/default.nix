{ inputs, ... }: {
  flake.modules.rex = { ... }: {
    imports = [ inputs.rex.homeManagerModules.default ];

    programs.rex = {
      enable = true;
      # ~/.ssh/config isn't home-manager managed; `rex terminfo setup` adds the guard there.
      sshGuard = false;
    };
  };
}
