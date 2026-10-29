{
  perSystem = { pkgs, ... }: {
    treefmt = {
      flakeCheck = false;
      programs = {
        deadnix.enable = true;
        just.enable = true;
        nixfmt = {
          enable = true;
          strict = true;
        };
        shfmt.enable = true;
        statix.enable = true;
      };
      projectRootFile = "flake.nix";
      settings.formatter.tombi = {
        command = pkgs.lib.getExe pkgs.tombi;
        includes = [ "*.toml" ];
        options = [
          "format"
          "--offline"
          "--quiet"
        ];
      };
    };
  };
}
