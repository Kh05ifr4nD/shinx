{
  perSystem = { config, pkgs, ... }: {
    pre-commit = {
      settings = {
        excludes = [ "\\.lock$" ];
        hooks = {
          check-json.enable = true;
          check-merge-conflicts.enable = true;
          check-yaml.enable = true;
          commit-msg = {
            enable = true;
            entry = "${pkgs.writeShellScript "add-dco" ''
              if ! grep -q "^Signed-off-by:" "$1"; then
                name=$(git config user.name)
                email=$(git config user.email)
                echo "" >> "$1"
                echo "Signed-off-by: $name <$email>" >> "$1"
              fi
            ''}";
            name = "Add DCO signoff";
            stages = [ "commit-msg" ];
          };
          end-of-file-fixer.enable = true;
          shellcheck.enable = true;
          statix.enable = true;
          tombi = {
            enable = true;
            entry = "${pkgs.lib.getExe pkgs.tombi} lint --offline --quiet";
            package = pkgs.tombi;
            types = [ "toml" ];
          };
          treefmt = {
            enable = true;
            packageOverrides.treefmt = config.treefmt.build.wrapper;
            verbose = true;
          };
          trim-trailing-whitespace.enable = true;
        };
        src = ../.;
      };
    };
  };
}
