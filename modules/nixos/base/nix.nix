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
        "https://cache-nix.kh05ifr4nd.cc"
        "https://cache.numtide.com"
        "https://cache.thalheim.io"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cache-nix.kh05ifr4nd.cc-1:cdH3k6L7Oi9dP2PnSQhSu+VPaI+zEf/2CLiO3db3S7E="
      ];
    };
  };
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
  };
}
