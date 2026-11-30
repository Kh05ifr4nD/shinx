{
  config,
  lib,
  flake,
  pkgs,
  ...
}:
let
  inherit (flake.config) user;
  installer = (pkgs.callPackage flake.inputs.sops-nix { }).sops-install-secrets;
in
{
  imports = [ flake.inputs.sops-nix.darwinModules.sops ];

  sops = {
    package = pkgs.writeShellScriptBin "sops-install-secrets" ''
      exec /usr/bin/lockf -k /var/run/shinx-sops-install.lock \
        ${installer}/bin/sops-install-secrets "$@"
    '';
    validationPackage = installer;
    age = {
      generateKey = false;
      keyFile = "${config.home-manager.users.${user.name}.xdg.configHome}/sops/age/keys.txt";
      plugins = [ pkgs.age-plugin-yubikey ];
      sshKeyPaths = [ ];
    };
    defaultSopsFile = ../../../secrets/aa3448.yaml;
    environment = {
      LC_ALL = "C";
      # sops-nix forces PATH to only the plugin dir, but sops-install-secrets
      # mounts a ramfs via getconf/hdiutil/newfs_hfs/mount on darwin.
      PATH = lib.mkForce "${lib.makeBinPath config.sops.age.plugins}:/usr/bin:/bin:/usr/sbin:/sbin";
      SOPS_AGE_KEY = builtins.readFile ../../../secrets/yubikey-identity.txt;
    };
    gnupg.sshKeyPaths = [ ];
    secrets = {
      "deepseek/apiKey" = {
        mode = "0400";
        owner = user.name;
      };
      "git-signing/key.conf" = {
        mode = "0400";
        owner = user.name;
      };
      "gpg/privateKey.asc" = {
        mode = "0400";
        owner = user.name;
      };
      "nix/githubAccessToken" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/aa3448Key" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/csvHostName" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/knownHosts" = {
        mode = "0400";
        owner = user.name;
        path = "${config.home-manager.users.${user.name}.home.homeDirectory}/.ssh/known_hosts.d/default";
      };
      "ssh/sevHostName" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/tdxHostName" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/xdsecHostName" = {
        mode = "0400";
        owner = user.name;
      };
      "ssh/xdsecPrivateKey" = {
        mode = "0400";
        owner = user.name;
        path = "${config.home-manager.users.${user.name}.home.homeDirectory}/.ssh/id_ed25519_xdsec";
      };
    };
    templates = {
      "nix/access-tokens.conf" = {
        mode = "0400";
        owner = user.name;
        content = ''
          access-tokens = github.com=${config.sops.placeholder."nix/githubAccessToken"}
        '';
      };
      "ssh/hosts.conf" = {
        mode = "0400";
        owner = user.name;
        content = ''
          Host csv
            HostName ${config.sops.placeholder."ssh/csvHostName"}

          Host sev
            HostName ${config.sops.placeholder."ssh/sevHostName"}

          Host tdx
            HostName ${config.sops.placeholder."ssh/tdxHostName"}

          Host xdsec
            HostName ${config.sops.placeholder."ssh/xdsecHostName"}
        '';
      };
    };
  };
}
