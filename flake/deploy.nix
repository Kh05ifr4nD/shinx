{
  inputs,
  lib,
  self,
  ...
}:
let
  inherit (host) config pkgs;
  # Use the cached nixpkgs binary for both the CLI and the remote activator.
  deployPkgs = pkgs.extend (
    lib.composeExtensions inputs.deploy-rs.overlays.default (
      _: prev: {
        deploy-rs = {
          inherit (pkgs) deploy-rs;
          inherit (prev.deploy-rs) lib;
        };
      }
    )
  );
  host = self.nixosConfigurations.acebgp;
  inherit (pkgs.stdenv.hostPlatform) system;
  uplink = config.systemd.network.networks."10-uplink";
in
{
  flake.checks.${system} = deployPkgs.deploy-rs.lib.deployChecks self.deploy;

  flake.deploy.nodes.acebgp = {
    hostname = lib.head (lib.splitString "/" (lib.head uplink.address));
    profiles.system = {
      path = deployPkgs.deploy-rs.lib.activate.nixos host;
      user = "root";
    };
    remoteBuild = true;
    sshOpts = [
      "-oBatchMode=yes"
      "-oControlPath=none"
      "-oStrictHostKeyChecking=yes"
      "-p"
      (toString (lib.head config.services.openssh.ports))
    ];
    sshUser = "root";
  };
}
