{
  controllerSecret,
  serverCidr,
  subscriptionId,
}:
let
  builtin = id: tag: {
    inherit id tag;
    type = "Built-in";
  };
  dnsRule = id: type: payload: server: {
    action = "route";
    client_subnet = "";
    disable_cache = false;
    enable = true;
    inherit
      id
      payload
      server
      type
      ;
    invert = false;
    match_response = "";
    tag = "";
  };
  dnsServer = id: type: server: server_port: detour: {
    inherit
      detour
      id
      server
      server_port
      type
      ;
    domain_resolver = "";
    hosts_path = [ ];
    inet4_range = "";
    inet6_range = "";
    interface = "";
    path = "";
    predefined = { };
    tag = id;
  };
  group = id: tag: outbounds: {
    exclude = "";
    hidden = false;
    icon = "";
    inherit id outbounds tag;
    include = "";
    interrupt_exist_connections = true;
    interval = "3m";
    tolerance = 150;
    type = "selector";
    url = "";
  };
  listen = port: {
    listen = "127.0.0.1";
    listen_port = port;
    tcp_fast_open = false;
    tcp_multi_path = false;
    udp_fragment = false;
  };
  profiles = [
    {
      dns = {
        client_subnet = "";
        disable_cache = false;
        disable_expire = false;
        final = "dns-remote";
        optimistic = {
          enabled = false;
          timeout = "3d";
        };
        # Resolve domestic traffic on domestic CDN nodes, including direct CONNECT requests.
        rules = [
          (dnsRule "InsertionPoint" "InsertionPoint" "" "")
          (dnsRule "sjtu-video-dns" "domain" "live.sjtu.edu.cn" "dns-bootstrap")
          (dnsRule "private-domains-dns" "rule_set" "geosite-private" "dns-bootstrap")
          (dnsRule "apple-cn-dns" "rule_set" "geosite-apple-cn" "dns-bootstrap")
          (dnsRule "cn-domains-dns" "rule_set" "geosite-cn" "dns-bootstrap")
        ];
        servers = [
          ((dnsServer "dns-bootstrap" "https" "223.5.5.5" "443" "") // { path = "/dns-query"; })
          (dnsServer "dns-remote" "tls" "8.8.8.8" "853" "outbound-select")
        ];
      };
      experimental = {
        cache_file = {
          # Keep persisted selector choices when profile IDs are renamed.
          cache_id = "ID_acebgpTun_cache";
          enabled = true;
          path = "cache.db";
          store_dns = true;
        };
        clash_api = {
          access_control_allow_origin = [ "*" ];
          access_control_allow_private_network = false;
          default_mode = "rule";
          external_controller = "127.0.0.1:20123";
          external_ui = "";
          external_ui_download_detour = "outbound-direct";
          external_ui_download_url = "";
          secret = controllerSecret;
        };
      };
      id = "profile-acebgp-tun";
      inbounds = [
        {
          direct = {
            listen = listen 53;
            network = "";
          };
          enable = true;
          id = "dns-in";
          tag = "dns-in";
          type = "direct";
        }
        {
          enable = true;
          id = "mixed-in";
          mixed = {
            listen = listen 20122;
            users = [ ];
          };
          tag = "mixed-in";
          type = "mixed";
        }
        {
          enable = true;
          id = "tun-in";
          tag = "tun-in";
          tun = {
            address = [ "172.18.0.1/30" ];
            auto_route = true;
            interface_name = "";
            mtu = 0;
            route_address = [ ];
            route_exclude_address = [
              "10.0.0.0/8"
              "100.64.0.0/10"
              "169.254.0.0/16"
              "172.16.0.0/12"
              "192.168.0.0/16"
              "fc00::/7"
              "fe80::/10"
              serverCidr
            ];
            strict_route = true;
          };
          type = "tun";
        }
      ];
      log = {
        disabled = false;
        level = "info";
        output = "";
        timestamp = false;
      };
      mixin = {
        config = "";
        format = "json";
        priority = "mixin";
      };
      name = "acebgp-tun";
      outbounds =
        let
          subscriptionRef = {
            id = subscriptionId;
            tag = subscriptionId;
            type = "Subscription";
          };
        in
        [
          (group "outbound-select" "🚀 节点选择" [ subscriptionRef ])
          (group "outbound-direct" "🎯 全球直连" [
            (builtin "direct" "direct")
            (builtin "block" "block")
          ])
          (group "outbound-block" "🛑 全球拦截" [
            (builtin "block" "block")
            (builtin "direct" "direct")
          ])
          (group "outbound-fallback" "🐟 漏网之鱼" [
            (builtin "outbound-select" "🚀 节点选择")
            (builtin "outbound-direct" "🎯 全球直连")
          ])
          (group "outbound-global" "GLOBAL" [
            (builtin "outbound-select" "🚀 节点选择")
            (builtin "outbound-direct" "🎯 全球直连")
            (builtin "outbound-block" "🛑 全球拦截")
            (builtin "outbound-fallback" "🐟 漏网之鱼")
          ])
        ];
      route = {
        auto_detect_interface = true;
        default_domain_resolver = {
          client_subnet = "";
          server = "dns-bootstrap";
        };
        default_http_client = "outbound-direct";
        default_interface = "";
        final = "outbound-fallback";
        find_process = false;
        rule_set = [
          (ruleset "geoip-cn" "geoip/cn")
          (ruleset "geoip-private" "geoip/private")
          (ruleset "geosite-ads" "geosite/category-ads-all")
          (ruleset "geosite-apple-cn" "geosite/apple@cn")
          (ruleset "geosite-cn" "geosite/cn")
          (ruleset "geosite-non-cn" "geosite/geolocation-!cn")
          (ruleset "geosite-private" "geosite/private")
        ];
        rules = [
          ((routeRule "hijack-dns-in" "inbound" "dns-in" "") // { action = "hijack-dns"; })
          ((routeRule "sniff-tun" "inbound" "tun-in" "") // { action = "sniff"; })
          ((routeRule "hijack-dns" "protocol" "dns" "") // { action = "hijack-dns"; })
          (routeRule "tailscale-ipv4-direct" "ip_cidr" "100.64.0.0/10" "outbound-direct")
          (routeRule "tailscale-ipv6-direct" "ip_cidr" "fd7a:115c:a1e0::/48" "outbound-direct")
          (routeRule "server-direct" "ip_cidr" serverCidr "outbound-direct")
          (routeRule "mode-direct" "clash_mode" "direct" "outbound-direct")
          (routeRule "mode-global" "clash_mode" "global" "outbound-global")
          (routeRule "InsertionPoint" "InsertionPoint" "" "")
          (routeRule "icmp-direct" "network" "icmp" "outbound-direct")
          (routeRule "block-quic" "protocol" "quic" "outbound-block")
          (routeRule "block-ads" "rule_set" "geosite-ads" "outbound-block")
          (routeRule "block-openai-sentry" "domain" "o33249.ingest.us.sentry.io" "outbound-block")
          (routeRule "block-statsig-exception" "domain_suffix" "statsigapi.net" "outbound-block")
          (routeRule "private-domains-direct" "rule_set" "geosite-private" "outbound-direct")
          (routeRule "apple-cn-direct" "rule_set" "geosite-apple-cn" "outbound-direct")
          # Resolve SJTU video explicitly before selecting its direct route.
          (
            (routeRule "sjtu-video-resolve" "domain" "live.sjtu.edu.cn" "")
            // {
              action = "resolve";
              server = "dns-bootstrap";
            }
          )
          (routeRule "sjtu-video-direct" "domain" "live.sjtu.edu.cn" "outbound-direct")
          (routeRule "cn-domains-direct" "rule_set" "geosite-cn" "outbound-direct")
          (routeRule "private-ips-direct" "rule_set" "geoip-private" "outbound-direct")
          (routeRule "cn-ips-direct" "rule_set" "geoip-cn" "outbound-direct")
          (routeRule "non-cn-proxy" "rule_set" "geosite-non-cn" "outbound-select")
        ];
      };
      script.code = ''
        const onGenerate = async (config) => {
          for (const outbound of config.outbounds) {
            if (outbound.type === "direct") outbound.domain_resolver = "dns-bootstrap";
          }
          return config;
        };
      '';
    }
  ];
  routeRule = id: type: payload: outbound: {
    action = "route";
    enable = true;
    inherit
      id
      outbound
      payload
      type
      ;
    invert = false;
    server = "";
    sniffer = [ ];
    strategy = "default";
  };
  ruleset = tag: path: {
    format = "binary";
    http_client = "";
    id = tag;
    path = "";
    rules = "";
    inherit tag;
    type = "remote";
    update_interval = "";
    url = "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@sing/geo/${path}.srs";
  };
in
profiles
