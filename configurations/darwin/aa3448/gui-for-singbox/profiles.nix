{ controllerSecret, serverCidr }:
let
  tailnetDomain = "tailcb0f5f.ts.net";
  group = id: tag: outbounds: {
    inherit id tag outbounds;
    type = "selector";
    interrupt_exist_connections = true;
    url = "";
    interval = "3m";
    tolerance = 150;
    include = "";
    exclude = "";
    icon = "";
    hidden = false;
  };
  builtin = id: tag: {
    inherit id tag;
    type = "Built-in";
  };
  routeRule = id: type: payload: outbound: {
    inherit
      id
      type
      payload
      outbound
      ;
    enable = true;
    invert = false;
    action = "route";
    sniffer = [ ];
    strategy = "default";
    server = "";
  };
  dnsRule = id: type: payload: server: {
    inherit
      id
      type
      payload
      server
      ;
    enable = true;
    invert = false;
    action = "route";
    disable_cache = false;
    client_subnet = "";
    match_response = "";
    tag = "";
  };
  ruleset = tag: path: {
    inherit tag;
    id = tag;
    type = "remote";
    format = "binary";
    url = "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@sing/geo/${path}.srs";
    http_client = "";
    update_interval = "";
    rules = "";
    path = "";
  };
  dnsServer = id: type: server: server_port: detour: {
    inherit
      id
      type
      server
      server_port
      detour
      ;
    tag = id;
    domain_resolver = "";
    path = "";
    interface = "";
    inet4_range = "";
    inet6_range = "";
    hosts_path = [ ];
    predefined = { };
  };
  listen = port: {
    listen = "127.0.0.1";
    listen_port = port;
    tcp_fast_open = false;
    tcp_multi_path = false;
    udp_fragment = false;
  };
  mkProfile =
    {
      name,
      subscription,
      cacheId,
      tun ? false,
    }:
    {
      inherit name;
      id = "profile-${name}";
      log = {
        disabled = false;
        level = "info";
        output = "";
        timestamp = false;
      };
      experimental = {
        clash_api = {
          external_controller = "127.0.0.1:20123";
          external_ui = "";
          external_ui_download_url = "";
          external_ui_download_detour = "outbound-direct";
          secret = controllerSecret;
          default_mode = "rule";
          access_control_allow_origin = [ "*" ];
          access_control_allow_private_network = false;
        };
        cache_file = {
          enabled = true;
          path = "cache.db";
          # Keep persisted selector choices when profile IDs are renamed.
          cache_id = cacheId;
          store_dns = true;
        };
      };
      inbounds = [
        {
          id = "mixed-in";
          type = "mixed";
          tag = "mixed-in";
          enable = true;
          mixed = {
            listen = listen 20122;
            users = [ ];
          };
        }
        {
          id = "dns-in";
          type = "direct";
          tag = "dns-in";
          enable = true;
          direct = {
            listen = listen 53;
            network = "";
          };
        }
        {
          id = "tun-in";
          type = "tun";
          tag = "tun-in";
          enable = tun;
          tun = {
            interface_name = "";
            address = [ "172.18.0.1/30" ];
            mtu = 0;
            auto_route = true;
            strict_route = tun;
            route_address = [ ];
            route_exclude_address =
              if tun then
                [
                  "10.0.0.0/8"
                  "172.16.0.0/12"
                  "192.168.0.0/16"
                  "169.254.0.0/16"
                  "100.64.0.0/10"
                  "fc00::/7"
                  "fe80::/10"
                  serverCidr
                ]
              else
                [ ];
          }
          // (if tun then { } else { stack = "mixed"; });
        }
      ];
      outbounds =
        let
          subscriptionRef = {
            id = "subscription-${subscription}";
            tag = "subscription-${subscription}";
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
        rules = [
          ((routeRule "hijack-dns-in" "inbound" "dns-in" "") // { action = "hijack-dns"; })
          ((routeRule "sniff-tun" "inbound" "tun-in" "") // { action = "sniff"; })
          ((routeRule "hijack-dns" "protocol" "dns" "") // { action = "hijack-dns"; })
        ]
        ++ (if tun then [ (routeRule "server-direct" "ip_cidr" serverCidr "outbound-direct") ] else [ ])
        ++ [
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
        rule_set = [
          (ruleset "geosite-ads" "geosite/category-ads-all")
          (ruleset "geoip-private" "geoip/private")
          (ruleset "geosite-private" "geosite/private")
          (ruleset "geoip-cn" "geoip/cn")
          (ruleset "geosite-apple-cn" "geosite/apple@cn")
          (ruleset "geosite-cn" "geosite/cn")
          (ruleset "geosite-non-cn" "geosite/geolocation-!cn")
        ];
        auto_detect_interface = true;
        default_interface = "";
        default_http_client = "outbound-direct";
        final = "outbound-fallback";
        find_process = false;
        default_domain_resolver = {
          server = "dns-bootstrap";
          client_subnet = "";
        };
      };
      dns = {
        servers = [
          ((dnsServer "dns-bootstrap" "https" "223.5.5.5" "443" "") // { path = "/dns-query"; })
          (dnsServer "dns-remote" "tls" "8.8.8.8" "853" "outbound-select")
          (dnsServer "dns-tailnet" "udp" "100.100.100.100" "53" "")
        ];
        # Resolve domestic traffic on domestic CDN nodes, including direct CONNECT requests.
        rules = [
          (dnsRule "InsertionPoint" "InsertionPoint" "" "")
          (dnsRule "tailnet-dns" "domain_suffix" tailnetDomain "dns-tailnet")
          (dnsRule "sjtu-video-dns" "domain" "live.sjtu.edu.cn" "dns-bootstrap")
          (dnsRule "private-domains-dns" "rule_set" "geosite-private" "dns-bootstrap")
          (dnsRule "apple-cn-dns" "rule_set" "geosite-apple-cn" "dns-bootstrap")
          (dnsRule "cn-domains-dns" "rule_set" "geosite-cn" "dns-bootstrap")
        ];
        disable_cache = false;
        disable_expire = false;
        client_subnet = "";
        final = "dns-remote";
        optimistic = {
          enabled = false;
          timeout = "3d";
        };
      };
      mixin = {
        priority = "mixin";
        format = "json";
        config = "";
      };
      script.code = ''
        const onGenerate = async (config) => {
          for (const outbound of config.outbounds) {
            if (outbound.type === "direct") outbound.domain_resolver = "dns-bootstrap";
          }
          // Use macOS routes for MagicDNS and tailnet connections. The utun index can change.
          config.dns.servers.find(s => s.tag === "dns-tailnet").inet4_bind_address = "0.0.0.0";
          config.outbounds.push({
            type: "direct", tag: "tailnet-direct", domain_resolver: "dns-tailnet",
            inet4_bind_address: "0.0.0.0", inet6_bind_address: "::"
          });
          // An explicit proxy can receive the hostname before the client resolves it.
          config.route.rules.unshift({
            domain_suffix: "${tailnetDomain}", action: "route", outbound: "tailnet-direct"
          });
          return config;
        };
      '';
    };
in
[
  (mkProfile {
    name = "ikuuu";
    subscription = "ikuuu";
    cacheId = "ID_5ihjoyq1";
  })
  (mkProfile {
    name = "acebgp-tun";
    subscription = "acebgp";
    cacheId = "ID_acebgpTun_cache";
    tun = true;
  })
]
