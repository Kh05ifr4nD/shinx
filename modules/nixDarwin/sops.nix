{ inputs, settings }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  installer = (pkgs.callPackage inputs.sops-nix { }).sops-install-secrets;
  # The Darwin installer mounts this RAM disk on boot and prunes numeric generations.
  runtime = "/run/secrets.d/osd";
  installSecrets = pkgs.writeShellScript "osd-install-secrets" ''
    set -eu
    ${installer}/bin/sops-install-secrets "$@"
    test -f /run/secrets.d/sops-nix-secretfs
    /usr/bin/install -d -m 0700 -o ${lib.escapeShellArg user.name} -g staff ${runtime}
  '';
  private = {
    mode = "0400";
    owner = user.name;
  };
  sshDir = "${config.home-manager.users.${user.name}.home.homeDirectory}/.ssh";
  inherit (settings) user;
in
{
  imports = [ inputs.sops-nix.darwinModules.sops ];

  options.osd.runtimeDirectory = lib.mkOption {
    type = lib.types.str;
    readOnly = true;
    default = runtime;
    description = "Private writable RAM directory recreated by sops-nix on boot.";
  };

  config.sops = {
    age.sshKeyPaths = [ ];
    environment.LC_ALL = "C";
    gnupg = {
      home = "/var/root/.osd-sops/${config.networking.hostName}";
      sshKeyPaths = [ ];
    };
    package = pkgs.writeShellScriptBin "sops-install-secrets" ''
      exec /usr/bin/lockf -k /var/run/osd-sops-install.lock \
        ${installSecrets} "$@"
    '';
    secrets = {
      "git-send-email/smtpPass" = private;
      "git-signing/key.conf" = private;
      "nix/accessTokensConfig" = private;
      "ssh/${config.networking.hostName}Key" = private // {
        path = "${sshDir}/id_ecdsa";
      };
      "ssh/hostsConfig" = private;
      "ssh/knownHosts" = private // {
        path = "${sshDir}/known_hosts.d/default";
      };
    };
    validationPackage = installer;
  };
}
