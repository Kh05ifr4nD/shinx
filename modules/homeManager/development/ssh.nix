{
  config,
  lib,
  osConfig,
  ...
}:
let
  host = osConfig.networking.hostName or null;
  hostKey =
    if host == null then
      "~/.ssh/id_ed25519"
    else
      secrets."ssh/${host}Key".path or "~/.ssh/id_ed25519_${host}";
  knownHostsSettings = {
    GlobalKnownHostsFile = "none";
    IdentitiesOnly = true;
    IdentityFile = [ hostKey ];
    StrictHostKeyChecking = true;
    UpdateHostKeys = false;
    UserKnownHostsFile = "~/.ssh/known_hosts.d/default";
  };
  nsec =
    alias: port:
    knownHostsSettings
    // {
      HostKeyAlias = alias;
      PasswordAuthentication = "no";
      Port = port;
      PreferredAuthentications = "publickey";
      User = config.home.username;
    };
  secretHosts = secrets."ssh/hostsConfig".path or null;
  secrets = osConfig.sops.secrets or { };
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
        ControlPath = "~/.ssh/master-%C";
        ControlPersist = "10m";
        ForwardAgent = false;
        HashKnownHosts = false;
        ServerAliveCountMax = 3;
        ServerAliveInterval = 0;
      };
      "github.com" = knownHostsSettings // {
        HostKeyAlias = "github.com";
        HostName = "github.com";
        User = "git";
      };
      "nsecCsv" = nsec "nsecCsv" 2512;
      "nsecSev" = nsec "nsecSev" 22326;
      "nsecTdx" = nsec "nsecTdx" 32226;
    };
  };
}
