{
  config,
  flake,
  lib,
  ...
}:

let
  inherit (flake.config) user;
  networkProxyEnv = import ../../proxy-env.nix { inherit lib; };
  guiSessionVariables = lib.filterAttrs (
    _: value: value != null && !lib.hasInfix "$" value
  ) config.home-manager.users.${user.name}.home.sessionVariables;
  guiSessionPath = lib.concatStringsSep ":" [
    "/etc/profiles/per-user/${user.name}/bin"
    "/run/current-system/sw/bin"
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
in
{
  launchd.user.envVariables = guiSessionVariables // {
    PATH = guiSessionPath;
  };
  nix.envVars = networkProxyEnv;
}
