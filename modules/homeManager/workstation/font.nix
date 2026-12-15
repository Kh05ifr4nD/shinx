{ lib, pkgs, ... }: {
  fonts.fontconfig = {
    defaultFonts = {
      monospace = [ "Maple Mono NF CN" ];
      serif = [ "LXGW WenKai" ];
    }
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
      emoji = [ "Apple Color Emoji" ];
      sansSerif = [ "PingFang SC" ];
    };
    enable = true;
  };
}
