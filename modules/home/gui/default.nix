{ pkgs, ... }: {
  imports = [ ./clipboard.nix ];

  qt.enable = pkgs.stdenv.hostPlatform.isLinux;
  xsession.numlock.enable = pkgs.stdenv.hostPlatform.isLinux;
}
