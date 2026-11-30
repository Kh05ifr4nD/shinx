{ lib, pkgs, ... }: {
  nix = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    package = lib.mkDefault pkgs.nix;
    settings = {
      http2 = false;
      connect-timeout = 8;
      stalled-download-timeout = 16;
    };
    extraOptions = ''
      !include /run/secrets/rendered/nix/access-tokens.conf
    '';
  };
}
