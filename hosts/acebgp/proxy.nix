{ config, pkgs, ... }:
let
  binary = "${pkgs.sing-box}/bin/sing-box";
in
{
  boot.extraModulePackages = [ (config.boot.kernelPackages.callPackage ./tcpBrutal.nix { }) ];
  boot.kernelModules = [ "brutal" ];
  networking.firewall.allowedTCPPorts = [ 443 ];
  systemd.services.sing-box = {
    after = [
      "network-online.target"
      "systemd-modules-load.service"
    ];
    description = "sing-box REALITY";
    serviceConfig = {
      AmbientCapabilities = [
        "CAP_NET_ADMIN"
        "CAP_NET_BIND_SERVICE"
      ];
      CapabilityBoundingSet = [
        "CAP_NET_ADMIN"
        "CAP_NET_BIND_SERVICE"
      ];
      DynamicUser = true;
      ExecStart = "${binary} run -c %d/config.json -D /var/lib/sing-box";
      ExecStartPre = "${binary} check -c %d/config.json";
      LoadCredential = "config.json:${config.sops.secrets.singBoxConfig.path}";
      NoNewPrivileges = true;
      Restart = "on-failure";
      RestartSec = "2s";
      StateDirectory = "sing-box";
      StateDirectoryMode = "0700";
    };
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
  };
}
