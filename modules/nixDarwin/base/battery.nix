{ lib, ... }:
let
  battery = common // {
    displaysleep = 5;
    hibernatemode = 25;
    lessbright = 0;
    lowpowermode = 1;
    sleep = 10;
    tcpkeepalive = 0;
    ttyskeepawake = 0;
  };
  charger = common // {
    displaysleep = 16;
    hibernatemode = 3;
    lowpowermode = 0;
    sleep = 16;
    tcpkeepalive = 1;
    ttyskeepawake = 1;
  };
  common = {
    powernap = 0;
    womp = 0;
  };
  pmset =
    source: options:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        key: value: "/usr/bin/pmset ${source} ${key} ${toString value} 2>/dev/null || true"
      ) options
    );
in
{
  power.sleep = {
    allowSleepByPowerButton = true;
    harddisk = 10;
  };

  system.activationScripts.postActivation.text = lib.mkAfter ''
    ${pmset "-b" battery}
    ${pmset "-c" charger}
    /usr/bin/defaults write /Library/Preferences/.GlobalPreferences.plist \
      com.apple.coremedia.optimizeVideoStreamingOnBattery -bool false || true
    /usr/bin/killall cfprefsd 2>/dev/null || true
  '';
}
