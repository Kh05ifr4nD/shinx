{
  config,
  lib,
  pkgs,
  ...
}:

let
  displayPreferences = {
    automaticBrightness = true;
    trueTone = true;
  };

  primaryUser = config.system.primaryUser;

  runBun = import ../../runBun.nix pkgs;
in
{
  system.activationScripts.postActivation.text = lib.mkAfter ''
    ${runBun ./display.ts [
      primaryUser
      (if displayPreferences.trueTone then "1" else "0")
      (lib.boolToString displayPreferences.automaticBrightness)
    ]}
  '';
}
