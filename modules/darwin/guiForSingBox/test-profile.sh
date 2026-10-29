#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

nix eval --impure --json --expr "import $root/configurations/darwin/aa3448/gui-for-singbox/profiles.nix { controllerSecret = \"test-only-placeholder\"; serverCidr = \"192.0.2.1/32\"; }" >"$work/profiles.json"

jq -e '
  length == 2
  and .[0].id == "profile-ikuuu"
  and .[1].id == "profile-acebgp-tun"
  and .[0].experimental.cache_file.cache_id == "ID_5ihjoyq1"
  and .[1].experimental.cache_file.cache_id == "ID_acebgpTun_cache"
  and .[0].outbounds[0].outbounds[1].id == "subscription-ikuuu"
  and .[0].outbounds[0].outbounds[1].tag == "subscription-ikuuu"
  and .[0].outbounds[0].outbounds[1].type == "Subscription"
  and .[1].outbounds[0].outbounds[1].id == "subscription-acebgp"
  and .[1].outbounds[0].outbounds[1].tag == "subscription-acebgp"
  and .[1].outbounds[0].outbounds[1].type == "Subscription"
' "$work/profiles.json" >/dev/null

jq -e '
  all(.[];
    ([.inbounds[] | select(.id == "dns-in")] as $dns
      | ($dns | length) == 1
        and $dns[0].type == "direct"
        and $dns[0].enable
        and $dns[0].direct.listen == {
          listen: "127.0.0.1",
          listen_port: 53,
          tcp_fast_open: false,
          tcp_multi_path: false,
          udp_fragment: false
        }
        and $dns[0].direct.network == "")
    and .route.rules[0].id == "hijack-dns-in"
    and .route.rules[0].type == "inbound"
    and .route.rules[0].payload == "dns-in"
    and .route.rules[0].action == "hijack-dns"
    and .route.rules[0].enable
    and (.route.rules[0].invert | not)
    and .route.rules[1].id == "sniff-tun"
    and ([.route.rules[] | select(.id == "hijack-dns" and .type == "protocol" and .payload == "dns" and .action == "hijack-dns")] | length) == 1
    and (.route.rules | map(.id) as $ids
      | ($ids | index("InsertionPoint")) > ($ids | index("mode-global"))
        and ($ids | index("InsertionPoint")) < ($ids | index("icmp-direct")))
    and .route.default_domain_resolver.server == "dns-bootstrap"
    and .dns.final == "dns-remote"
    and (.dns.servers | length) == 2
    and ([.dns.rules[] | select(.id != "InsertionPoint")] as $rules
      | ($rules | length) == 1
        and ([$rules[] | select(.id == "sjtu-video-dns")][0]
          | .type == "domain"
        and .payload == "live.sjtu.edu.cn"
        and .server == "dns-bootstrap"
        and .action == "route"
        and .enable))
    and (.route.rules | map(.id) as $ids
      | ($ids | index("sjtu-video-resolve")) > ($ids | index("mode-global"))
        and ($ids | index("sjtu-video-direct")) == (($ids | index("sjtu-video-resolve")) + 1)
        and ($ids | index("sjtu-video-direct")) < ($ids | index("cn-domains-direct")))
    and ([.route.rules[] | select(.id == "sjtu-video-resolve")][0]
      | .type == "domain" and .payload == "live.sjtu.edu.cn"
        and .action == "resolve" and .server == "dns-bootstrap" and .enable)
    and ([.route.rules[] | select(.id == "sjtu-video-direct")][0]
      | .type == "domain" and .payload == "live.sjtu.edu.cn"
        and .action == "route" and .outbound == "outbound-direct" and .enable)
    and ([.dns.servers[] | select(.id == "dns-bootstrap")] as $bootstrap
      | ($bootstrap | length) == 1
        and $bootstrap[0].type == "https"
        and $bootstrap[0].server == "223.5.5.5"
        and $bootstrap[0].server_port == "443"
        and $bootstrap[0].path == "/dns-query"
        and $bootstrap[0].detour == "")
    and ([.dns.servers[] | select(.id == "dns-remote")] as $remote
      | ($remote | length) == 1
        and $remote[0].type == "tls"
        and $remote[0].server == "8.8.8.8"
        and $remote[0].server_port == "853"
        and $remote[0].detour == "outbound-select")
  )
' "$work/profiles.json" >/dev/null

jq -e '.[0].inbounds[] | select(.id == "tun-in") | .enable == false and .tun.strict_route == false' "$work/profiles.json" >/dev/null
jq -e '.[1].inbounds[] | select(.id == "tun-in") | .enable == true and .tun.strict_route == true' "$work/profiles.json" >/dev/null

node_bin=${NODE:-node}
"$node_bin" --input-type=module - "$work/profiles.json" <<'NODE'
import { readFileSync } from 'node:fs';

const profiles = JSON.parse(readFileSync(process.argv[2], 'utf8'));
for (const profile of profiles) {
  const onGenerate = new Function(`${profile.script.code}; return onGenerate`)();
  const generated = await onGenerate({
    outbounds: [
      { type: 'direct', tag: 'direct' },
      { type: 'shadowsocks', tag: 'proxy' },
    ],
  });
  const cacheDns = profile.dns.rules.find(rule => rule.enable && rule.type === 'domain' && rule.payload === 'cache.numtide.com');
  const cacheRoute = profile.route.rules.filter(rule => rule.enable && rule.type === 'domain' && rule.payload === 'cache.numtide.com');
  if ((cacheDns?.server ?? profile.dns.final) !== 'dns-remote' || cacheRoute.length !== 0) {
    throw new Error(`${profile.id}: cache must follow remote DNS and normal NTT proxy selection`);
  }
  if (generated.outbounds[0].domain_resolver !== 'dns-remote') {
    throw new Error(`${profile.id}: direct outbound lacks dns-remote resolver`);
  }
  if ('domain_resolver' in generated.outbounds[1]) {
    throw new Error(`${profile.id}: non-direct outbound was changed`);
  }
}
console.log('PASS: onGenerate sets dns-remote for direct outbounds only');
NODE

printf '%s\n' 'PASS: cache follows NTT proxy while prior SJTU domestic routing remains intact'
