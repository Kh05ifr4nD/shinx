{
  perSystem = { config, pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      inputsFrom = with config; [
        pre-commit.devShell
        treefmt.build.devShell
      ];
      meta.description = "Development tools for On a Snowy Day system and home configurations";
      name = "onASnowyDay";
      packages = with pkgs; [
        bun
        deploy-rs
        gnupg
        nh
        nix-fast-build
        nixd
        nixos-anywhere
        nushell
        sops
        (pkgs.writeShellApplication {
          name = "osd-import-gpg";
          runtimeInputs = [
            gnupg
            sops
            git
          ];
          text = ''
            # Explicit recovery only. Keep the exported key out of /run and the store.
            root=$(git rev-parse --show-toplevel)
            sops decrypt --extract '["gpg"]["privateKey.asc"]' \
              "$root/secrets/appleA3448.yaml" | gpg --batch --import
          '';
        })
      ];
      shellHook = ''
        if [[ $- == *i* ]] && [[ -z "''${IN_NU_DEVSHELL:-}" ]]; then
          export IN_NU_DEVSHELL=1
          exec ${pkgs.lib.getExe pkgs.nushell}
        fi
      '';
      SOPS_GPG_EXEC = pkgs.writeShellScript "sops-gpg" ''
        exec ${pkgs.lib.getExe pkgs.gnupg} --homedir "''${XDG_CONFIG_HOME:-$HOME/.config}/sops/gnupg" "$@"
      '';
    };
  };
}
