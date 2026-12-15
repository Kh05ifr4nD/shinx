{ inputs, settings }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  configFile = pkgs.writeText "tailscaled.json" (
    builtins.toJSON {
      # sing-box handles split DNS for this tailnet.
      acceptDNS = false;
      acceptRoutes = true;
      hostname = config.networking.hostName;
      locked = false;
      operatorUser = settings.user.name;
      version = "alpha0";
    }
  );
  stateDir = "/var/db/tailscale";
  tailscale = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.tailscale-utun;
in
{
  # Resolve the control plane and DERP before the GUI starts its local DNS.
  environment.etc."resolver/tailscale.com".text = ''
    nameserver 223.5.5.5
    nameserver 119.29.29.29
  '';

  environment.systemPackages = [ tailscale ];
  launchd.daemons.tailscaled = {
    # nix-darwin's command waits for /nix/store before starting at the login window.
    command = lib.escapeShellArgs [
      "${tailscale}/bin/tailscaled"
      "--config=${configFile}"
      "--statedir=${stateDir}"
    ];
    serviceConfig = {
      EnvironmentVariables.TS_LOGS_DIR = stateDir;
      KeepAlive.SuccessfulExit = false;
      Label = "com.tailscale.tailscaled";
      RunAtLoad = true;
    };
  };
  system.activationScripts.preActivation.text = ''
    /usr/bin/install -d -o root -g wheel -m 0700 ${stateDir}
  '';
}
