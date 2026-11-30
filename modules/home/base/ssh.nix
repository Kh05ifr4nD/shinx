{ lib, osConfig, ... }:
let
  hostKey =
    osConfig.sops.secrets."ssh/aa3448Key".path or (
      if osConfig == null then "~/.ssh/id_ed25519" else "~/.ssh/id_ed25519_${osConfig.modules.host.name}"
    );
  secretHosts = osConfig.sops.templates."ssh/hosts.conf".path or null;
  knownHostsSettings = {
    GlobalKnownHostsFile = "none";
    StrictHostKeyChecking = true;
    UpdateHostKeys = false;
    UserKnownHostsFile = "~/.ssh/known_hosts.d/default";
  };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = lib.optional (secretHosts != null) secretHosts;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        ControlMaster = "auto";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "10m";
        ForwardAgent = false;
        HashKnownHosts = false;
        ServerAliveCountMax = 3;
        ServerAliveInterval = 0;
      };
      "csv" = knownHostsSettings // {
        HostKeyAlias = "csv";
        ControlMaster = "no";
        ControlPath = "none";
        ControlPersist = "no";
        IdentitiesOnly = true;
        IdentityFile = [ hostKey ];
        PasswordAuthentication = "no";
        Port = 2512;
        PreferredAuthentications = "publickey";
        User = "meandssh";
      };
      "github.com" = knownHostsSettings // {
        HostKeyAlias = "github.com";
        HostName = "github.com";
        IdentitiesOnly = true;
        IdentityFile = [ "/run/secrets/ssh/aa3448Key" ];
        User = "git";
      };
      "sev" = knownHostsSettings // {
        HostKeyAlias = "sev";
        ControlMaster = "no";
        ControlPath = "none";
        ControlPersist = "no";
        IdentitiesOnly = true;
        IdentityFile = [ hostKey ];
        PasswordAuthentication = "no";
        Port = 22326;
        PreferredAuthentications = "publickey";
        User = "meandssh";
      };
      "tdx" = knownHostsSettings // {
        HostKeyAlias = "tdx";
        ControlMaster = "no";
        ControlPath = "none";
        ControlPersist = "no";
        IdentitiesOnly = true;
        IdentityFile = [ hostKey ];
        PasswordAuthentication = "no";
        Port = 32226;
        PreferredAuthentications = "publickey";
        User = "meandssh";
      };
      "xdsec" = knownHostsSettings // {
        HostKeyAlias = "xdsec";
        IdentitiesOnly = true;
        IdentityFile = [ "~/.ssh/id_ed25519_xdsec" ];
        PasswordAuthentication = "no";
        Port = 17856;
        PreferredAuthentications = "publickey";
        User = "xdsec";
      };
    };
  };
}
