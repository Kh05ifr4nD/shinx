{ proxyEnv, user, ... }: {
  nix = {
    envVars = proxyEnv;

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
      connect-timeout = 8;
      fallback = true;
      keep-derivations = false;
      keep-outputs = false;
      stalled-download-timeout = 16;
      trusted-users = [ user.name ];
      warn-dirty = true;
    };
  };

  nixpkgs.config.allowUnfree = true;
}
