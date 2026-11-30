{ flake, lib, ... }:
let
  inherit (flake.config) user;
in
{
  nix = {
    gc = {
      automatic = true;
      interval = [
        {
          Hour = 2;
          Minute = 19;
          Weekday = 7;
        }
      ];
      options = "--delete-older-than 7d";
    };

    optimise = {
      automatic = true;
      interval = [
        {
          Hour = 5;
          Minute = 15;
          Weekday = 7;
        }
      ];
    };

    settings = {
      accept-flake-config = true;
      allowed-users = [ user.name ];
      http2 = false;
      connect-timeout = 8;
      download-attempts = 4;
      fallback = true;
      keep-derivations = false;
      keep-outputs = false;
      narinfo-cache-negative-ttl = 60;
      substituters = lib.mkBefore [
        "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store"
        "https://mirror.nju.edu.cn/nix-channels/store"
        "https://cache.numtide.com"
        "https://cache.thalheim.io"
        "https://nix-community.cachix.org"
      ];
      stalled-download-timeout = 16;
      trusted-users = [ user.name ];
      warn-dirty = true;
    };
  };

  nixpkgs.config.allowUnfree = true;
}
