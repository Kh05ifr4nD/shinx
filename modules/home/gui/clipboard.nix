{ lib, pkgs, ... }: {
  home.packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    with pkgs;
    [
      wl-clipboard
      xclip
      xsel
    ]
  );
}
