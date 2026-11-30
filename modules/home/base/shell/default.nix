{
  config,
  lib,
  pkgs,
  ...
}:
let
  xdgEnvironment = {
    XDG_CACHE_HOME = config.xdg.cacheHome;
    XDG_CONFIG_HOME = config.xdg.configHome;
    XDG_DATA_HOME = config.xdg.dataHome;
    XDG_STATE_HOME = config.xdg.stateHome;
  };
in
{
  home.sessionPath = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];

  programs = {
    atuin = {
      enable = true;
      enableNushellIntegration = true;
    };
    carapace = {
      enable = true;
      enableNushellIntegration = true;
    };
    nushell = {
      enable = true;
      settings.show_banner = false;
      package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        pkgs.symlinkJoin {
          name = "nushell-session-${pkgs.nushell.version}";
          paths = [ pkgs.nushell ];
          nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
          postBuild = ''
            wrapProgram $out/bin/nu ${
              lib.concatStringsSep " " (
                lib.mapAttrsToList (name: value: "--set ${name} ${lib.escapeShellArg value}") xdgEnvironment
              )
            }
          '';
          inherit (pkgs.nushell) meta;
          passthru = pkgs.nushell.passthru // {
            unwrapped = pkgs.nushell;
          };
        }
      );
      loadSessionVariables = true;
      shellAliases = {
        cd = "z";
        j = "just";
      };
    };
    starship = {
      enable = true;
      enableNushellIntegration = true;
      settings = fromTOML (builtins.readFile ./starship.toml);
    };
    zellij = {
      enable = true;
    };
  };
}
