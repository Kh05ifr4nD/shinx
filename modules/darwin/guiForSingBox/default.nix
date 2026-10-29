{
  config,
  flake,
  lib,
  pkgs,
  ...
}:
let
  inherit (flake.config) user;
  appSupport = "/Users/${user.name}/Library/Application Support/GUI.for.SingBox";
  appBundleData = "/Applications/GUI.for.SingBox.app/Contents/MacOS/data";
  appBundleMacOS = "/Applications/GUI.for.SingBox.app/Contents/MacOS";
  configDir = "${flake.inputs.self}/configurations/darwin/${config.modules.host.name}/gui-for-singbox";
  secretFile = {
    mode = "0400";
    owner = user.name;
  };
  placeholder = name: config.sops.placeholder.${name};
  # One sops value. Nix fills the node and the /32 direct-route spots.
  server = placeholder "gui-for-singbox/server";
  serverCidr = "${server}/32";
  subscription = name: type: url: {
    inherit name type url;
    id = "subscription-${name}";
    website = "";
    path = "data/subscribes/${name}.json";
    include = "";
    exclude = "";
    includeProtocol = "";
    excludeProtocol = "direct|reject|selector|urltest|block|dns|shadowsocksr";
    proxyPrefix = "";
    requestProxyMode = "global";
    customProxy = "";
    disabled = false;
    inSecure = false;
    requestMethod = "GET";
    requestTimeout = 15;
    header = {
      request = if type == "Http" then { User-Agent = "clash.meta/mihomo"; } else { };
      response = { };
    };
    script = "const onSubscribe = async (proxies, subscription) => {\n  return { proxies, subscription }\n}";
  };
  syncState = pkgs.writeShellApplication {
    name = "sync-singbox-state";
    runtimeInputs = [
      pkgs.jq
      pkgs.yq-go
    ];
    text = builtins.readFile ./sync-state.sh;
  };
  acebgpNode = {
    multiplex = {
      enabled = true;
      max_connections = 1;
      min_streams = 4;
      protocol = "h2mux";
      brutal = {
        enabled = true;
        up_mbps = 95;
        down_mbps = 95;
      };
    };
    tcp_keep_alive = "15s";
    tcp_keep_alive_interval = "5s";
    inherit server;
    server_port = 443;
    tag = "🇺🇸 ACEBGP NTT";
    tcp_fast_open = false;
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
in
{
  imports = [ ./guard.nix ];

  system.build.guiForSingBoxSync = syncState;

  networking = {
    dns = [ "127.0.0.1" ];
    knownNetworkServices = [ "Wi-Fi" ];
  };

  sops.secrets = {
    "gui-for-singbox/clash-api-secret" = secretFile;
    "gui-for-singbox/ikuuu-url" = secretFile;
    "gui-for-singbox/reality-public-key" = secretFile;
    "gui-for-singbox/reality-short-id" = secretFile;
    "gui-for-singbox/server" = secretFile;
    "gui-for-singbox/subscribes/ikuuu.json" = secretFile;
    "gui-for-singbox/uuid-mux" = secretFile;
  };

  sops.templates = {
    "gui-for-singbox/profiles.yaml" = {
      mode = "0600";
      owner = user.name;
      content = builtins.toJSON (
        import "${configDir}/profiles.nix" {
          controllerSecret = placeholder "gui-for-singbox/clash-api-secret";
          inherit serverCidr;
        }
      );
    };
    "gui-for-singbox/subscribes.yaml" = {
      mode = "0600";
      owner = user.name;
      content = builtins.toJSON [
        (subscription "ikuuu" "Http" (placeholder "gui-for-singbox/ikuuu-url"))
        (subscription "acebgp" "Manual" "")
      ];
    };
    "gui-for-singbox/subscribes/acebgp.json" = {
      mode = "0600";
      owner = user.name;
      content = builtins.toJSON [ acebgpNode ];
    };
  };

  # mkOrder after sops-nix's mkAfter secrets install: the sync reads files
  # under /run/secrets rendered by sops-install-secrets.
  system.activationScripts.postActivation.text = lib.mkOrder 2000 ''
    /usr/sbin/networksetup -setv6off 'Wi-Fi'

    echo >&2 "syncing GUI.for.SingBox configuration..."

    install -d -m 0755 -o ${lib.escapeShellArg user.name} -g staff ${lib.escapeShellArg appSupport}
    install -d -m 0755 -o ${lib.escapeShellArg user.name} -g staff ${lib.escapeShellArg "${appSupport}/subscribes"}
    install -d -m 0755 -o ${lib.escapeShellArg user.name} -g staff ${lib.escapeShellArg "${appSupport}/sing-box"}

    if [ -d ${lib.escapeShellArg appBundleMacOS} ]; then
      if [ -e ${lib.escapeShellArg appBundleData} ] && [ ! -L ${lib.escapeShellArg appBundleData} ]; then
        backup="${appBundleData}.bak.$(date +%Y%m%d%H%M%S)"
        mv ${lib.escapeShellArg appBundleData} "$backup"
        echo >&2 "moved existing GUI.for.SingBox app data to $backup"
      fi

      if [ -L ${lib.escapeShellArg appBundleData} ]; then
        current="$(readlink ${lib.escapeShellArg appBundleData})"
        if [ "$current" != ${lib.escapeShellArg appSupport} ]; then
          rm ${lib.escapeShellArg appBundleData}
          ln -s ${lib.escapeShellArg appSupport} ${lib.escapeShellArg appBundleData}
        fi
      elif [ ! -e ${lib.escapeShellArg appBundleData} ]; then
        ln -s ${lib.escapeShellArg appSupport} ${lib.escapeShellArg appBundleData}
      fi
    fi

    /usr/bin/sudo -u ${lib.escapeShellArg user.name} -- ${lib.getExe syncState} \
      ${lib.escapeShellArg appSupport} \
      ${lib.escapeShellArg config.sops.templates."gui-for-singbox/profiles.yaml".path} \
      ${lib.escapeShellArg config.sops.templates."gui-for-singbox/subscribes.yaml".path} \
      ${lib.escapeShellArg config.sops.templates."gui-for-singbox/subscribes/acebgp.json".path} \
      ${lib.escapeShellArg config.sops.secrets."gui-for-singbox/subscribes/ikuuu.json".path} \
      ${lib.escapeShellArg "${configDir}/preferences.yaml"}

    for core in ${lib.escapeShellArg "${appSupport}/sing-box/sing-box"} \
      ${lib.escapeShellArg "${appSupport}/sing-box/sing-box-latest"}; do
      if [ -f "$core" ] && [ ! -L "$core" ]; then
        chown root:admin "$core"
        chmod 4755 "$core"
      fi
    done
  '';
}
