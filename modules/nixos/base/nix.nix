{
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
      show-trace = true;
      stalled-download-timeout = 12;
    };
  };
  nixpkgs.config.allowUnfree = true;
}
