{ lib, ... }: {
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
    };
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };
    settings = {
      auto-optimise-store = true;
      connect-timeout = 4;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      narinfo-cache-negative-ttl = 60;
      show-trace = true;
      stalled-download-timeout = 12;
      substituters = lib.mkBefore [
        "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store"
        "https://mirror.nju.edu.cn/nix-channels/store"
        "https://cache.numtide.com"
        "https://cache.thalheim.io"
        "https://nix-community.cachix.org"
      ];
    };
  };
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
  };
}
