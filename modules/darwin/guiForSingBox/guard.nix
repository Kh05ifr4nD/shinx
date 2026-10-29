{ lib, pkgs, ... }:
let
  guard = pkgs.writeShellApplication {
    name = "singbox-guard";
    runtimeInputs = [ pkgs.jq ];
    text = builtins.readFile ./guard.sh;
  };
in
{
  system.build.guiForSingBoxGuard = guard;
  launchd.daemons.shinx-proxy-guard = {
    serviceConfig = {
      ProgramArguments = [ (lib.getExe guard) ];
      RunAtLoad = true;
      StartInterval = 300;
      WatchPaths = [ "/Library/Preferences/SystemConfiguration/NetworkInterfaces.plist" ];
    };
  };
}
