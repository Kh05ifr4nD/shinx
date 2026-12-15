{
  perSystem = { pkgs, ... }: {
    treefmt = {
      flakeCheck = false;
      programs = {
        deadnix.enable = true;
        nixfmt = {
          enable = true;
          priority = 1;
          strict = true;
        };
        shfmt.enable = true;
        statix.enable = true;
        stylua = {
          enable = true;
          settings = {
            indent_type = "Spaces";
            indent_width = 2;
          };
        };
        tombi.enable = true;
      };
      projectRootFile = "flake.nix";
      settings.formatter = {
        bun = {
          command = pkgs.bun;
          excludes = [ "secrets/**" ];
          includes = [
            "*.json"
            "*.ts"
            "*.yaml"
            "*.yml"
          ];
          options = [
            "fmt"
            "--no-script"
          ];
        };
        tombi.options = [ "--quiet" ];
      };
    };
  };
}
