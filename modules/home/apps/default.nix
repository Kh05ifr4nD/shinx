{ lib, pkgs, ... }: {
  home.packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    with pkgs;
    [
      libreoffice-qt-stable
      obs-studio
      vlc
    ]
  );
}
