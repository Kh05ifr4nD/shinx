settings:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  acebgpNode = {
    multiplex = {
      brutal = {
        down_mbps = 95;
        enabled = true;
        up_mbps = 95;
      };
      enabled = true;
      max_connections = 1;
      min_streams = 4;
      protocol = "h2mux";
    };
    inherit server;
    server_port = 443;
    tag = "🇺🇸 ACEBGP NTT";
    tcp_fast_open = false;
    tcp_keep_alive = "15s";
    tcp_keep_alive_interval = "5s";
    tls = {
      enabled = true;
      reality = {
        enabled = true;
        public_key = placeholder "gui-for-singbox/reality-public-key";
        short_id = placeholder "gui-for-singbox/reality-short-id";
      };
      server_name = "www.cloudflare.com";
      utls = {
        enabled = true;
        fingerprint = "chrome";
      };
    };
    type = "vless";
    uuid = placeholder "gui-for-singbox/uuid-mux";
  };
  appSupport = "/Users/${user.name}/Library/Application Support/GUI.for.SingBox";
  configDir = ../../../hosts + "/${config.networking.hostName}/guiForSingBox";
  installer = pkgs.callPackage ./install.nix { };
  placeholder = name: config.sops.placeholder.${name};
  # Only the installer needs the individual inputs. The GUI reads rendered files.
  secretFile = {
    mode = "0400";
    owner = "root";
  };
  # One sops value. Nix fills the node and the /32 direct-route spots.
  server = placeholder "gui-for-singbox/server";
  serverCidr = "${server}/32";
  subscription = {
    customProxy = "";
    disabled = false;
    download = 0;
    exclude = "";
    excludeProtocol = "direct|reject|selector|urltest|block|dns|shadowsocksr";
    expire = 0;
    header = {
      request = { };
      response = { };
    };
    id = "subscription-acebgp";
    include = "";
    includeProtocol = "";
    inSecure = false;
    name = "acebgp";
    path = "data/subscribes/acebgp.json";
    proxies = [
      {
        id = "node-acebgp-ntt";
        inherit (acebgpNode) tag type;
      }
    ];
    proxyPrefix = "";
    requestMethod = "GET";
    requestProxyMode = "global";
    requestTimeout = 15;
    script = "const onSubscribe = async (proxies, subscription) => {\n  return { proxies, subscription }\n}";
    total = 0;
    type = "Manual";
    updateTime = 0;
    upload = 0;
    url = "";
    website = "";
  };
  templateDir = builtins.dirOf config.sops.templates."gui-for-singbox/profiles.yaml".path;
  inherit (settings) user;
in
{
  networking = {
    dns = [ "127.0.0.1" ];
    knownNetworkServices = [ "Wi-Fi" ];
  };

  sops.secrets = {
    "gui-for-singbox/clash-api-secret" = secretFile;
    "gui-for-singbox/reality-public-key" = secretFile;
    "gui-for-singbox/reality-short-id" = secretFile;
    "gui-for-singbox/server" = secretFile;
    "gui-for-singbox/uuid-mux" = secretFile;
  };

  sops.templates = {
    "gui-for-singbox/profiles.yaml" = {
      content = builtins.toJSON (
        import (configDir + "/profiles.nix") {
          controllerSecret = placeholder "gui-for-singbox/clash-api-secret";
          inherit serverCidr;
          subscriptionId = subscription.id;
        }
      );
      mode = "0600";
      owner = user.name;
    };
    "gui-for-singbox/subscribes.yaml" = {
      content = builtins.toJSON [ subscription ];
      mode = "0600";
      owner = user.name;
    };
    "gui-for-singbox/subscribes/acebgp.json" = {
      content = builtins.toJSON [ acebgpNode ];
      mode = "0600";
      owner = user.name;
    };
  };

  # Run after sops-nix. Only the user manages files inside the application directory.
  system.activationScripts.postActivation.text = lib.mkOrder 2000 ''
    /usr/sbin/networksetup -setv6off 'Wi-Fi'

    /usr/bin/sudo -u ${lib.escapeShellArg user.name} -- ${
      lib.escapeShellArgs [
        (lib.getExe installer)
        appSupport
        templateDir
        config.osd.runtimeDirectory
        "${configDir + "/preferences.yaml"}"
      ]
    }
  '';
}
