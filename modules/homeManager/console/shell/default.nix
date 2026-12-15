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
  home = {
    packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.ghostty.terminfo ];
    sessionPath = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin [
      "/opt/homebrew/bin"
      "/opt/homebrew/sbin"
    ];
    # System ncurses on standalone Linux hosts also needs the Nix profile path.
    sessionVariables.TERMINFO_DIRS = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
      lib.mkDefault "${config.home.profileDirectory}/share/terminfo:$TERMINFO_DIRS:"
    );
  };

  programs = {
    atuin.enable = true;
    carapace.enable = true;
    nushell = {
      enable = true;
      loadSessionVariables = true;
      package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        pkgs.symlinkJoin {
          inherit (pkgs.nushell) meta;
          name = "nushell-session-${pkgs.nushell.version}";
          nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
          passthru = pkgs.nushell.passthru // {
            unwrapped = pkgs.nushell;
          };
          paths = [ pkgs.nushell ];
          postBuild = ''
            wrapProgram $out/bin/nu ${
              lib.concatStringsSep " " (
                lib.mapAttrsToList (name: value: "--set ${name} ${lib.escapeShellArg value}") xdgEnvironment
              )
            }
          '';
        }
      );
      settings.show_banner = false;
      shellAliases.cd = "z";
    };
    starship = {
      enable = true;
      settings = fromTOML (builtins.readFile ./starship.toml);
    };
    zellij = {
      enable = true;
    };
    zsh = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      enable = true;
      enableCompletion = false;
      package = null;
    };
  };
}
