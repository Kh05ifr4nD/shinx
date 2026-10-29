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
      http2 = false;
      connect-timeout = 8;
      download-attempts = 4;
      fallback = true;
      keep-derivations = false;
      keep-outputs = false;
      narinfo-cache-negative-ttl = 60;
      stalled-download-timeout = 16;
    };
  };
}
