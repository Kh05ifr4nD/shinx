{
  perSystem = { config, pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      inputsFrom = with config; [
        pre-commit.devShell
        treefmt.build.devShell
      ];
      meta.description = "Home Manager & Nix Darwin & NixOS Configurations Based on https://github.com/srid/nixos-unified";
      name = "shinx";
      packages = with pkgs; [
        age
        age-plugin-yubikey
        nixd
        nushell
        sops
      ];
      SOPS_AGE_KEY = builtins.readFile ../../secrets/yubikey-identity.txt;
      shellHook = ''
        if [[ $- == *i* ]] && [[ -z "''${IN_NU_DEVSHELL:-}" ]]; then
          export IN_NU_DEVSHELL=1
          exec ${pkgs.lib.getExe pkgs.nushell}
        fi
      '';
    };
  };
}
