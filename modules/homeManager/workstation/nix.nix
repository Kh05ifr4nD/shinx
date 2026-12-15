{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  tokens = osConfig.sops.secrets."nix/accessTokensConfig".path or null;
in
{
  nix = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    extraOptions = lib.optionalString (tokens != null) ''
      !include ${tokens}
    '';
    package = lib.mkDefault pkgs.nix;
  };
}
