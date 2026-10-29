#!/usr/bin/env bash
# Apple PF evaluates quick child rules through the com.apple/* root hook.
# Root-created sockets remain trusted; this guards ordinary local TCP/UDP.
[[ $EUID == 0 ]] || {
  echo "singbox-guard requires root" >&2
  exit 1
}
umask 077
anchor=com.apple/000.shinx-proxy
base=/var/run/shinx-proxy-guard
/usr/bin/shlock -p $$ -f "$base.lock" || exit 1
trap '/bin/rm -f "$base.next" "$base.tailscale.next" "$base.lock"' EXIT

if [[ ${1:-load} == stop ]]; then
  /sbin/pfctl -a "$anchor" -F rules
  if [[ -f $base.token ]]; then
    /sbin/pfctl -X "$(<"$base.token")"
    /bin/rm -f "$base.token"
  fi
  /bin/rm -f "$base.rules"
  exit 0
fi
[[ ${1:-load} == load && $# -le 1 ]] || exit 2
if map=$(/usr/bin/curl --fail --silent --show-error --connect-timeout 3 --max-time 10 \
  --proxy http://127.0.0.1:20122 https://controlplane.tailscale.com/derpmap/default) &&
  relays=$(jq -er '[.Regions[].Nodes[].IPv4 // empty |
    select(test("^[0-9]+(\\.[0-9]+){3}$")) |
    select(split(".") | all(.[]; tonumber <= 255))] | unique |
    if length > 0 then .[] else error("empty DERP map") end' <<<"$map"); then
  printf '192.200.0.0/24\n199.165.136.0/24\n%s\n' "$relays" >"$base.tailscale.next"
  /bin/mv "$base.tailscale.next" "$base.tailscale"
elif [[ ! -f $base.tailscale ]]; then
  printf '192.200.0.0/24\n199.165.136.0/24\n' >"$base.tailscale"
fi
hook='^[[:space:]]*anchor[[:space:]]+"com\.apple/\*"([[:space:]]|$)'
/usr/bin/grep -Eq "$hook" /etc/pf.conf || {
  echo "Missing com.apple/* hook in /etc/pf.conf" >&2
  exit 1
}
root_rules=$(/sbin/pfctl -sr)
if [[ -z $root_rules ]]; then
  /sbin/pfctl -nf /etc/pf.conf
  /sbin/pfctl -f /etc/pf.conf
else
  /usr/bin/grep -Eq "$hook" <<<"$root_rules" || {
    echo "Active PF rules lack com.apple/*; refusing to replace them" >&2
    exit 1
  }
fi
devices=$(/usr/sbin/networksetup -listallhardwareports | /usr/bin/awk '
  $1 == "Device:" && $2 ~ /^(en|bridge)[0-9]+$/ { printf "%s ", $2 }')
read -r -a interfaces <<<"$devices"
[[ ${#interfaces[@]} -gt 0 ]] || {
  echo "No physical interfaces found" >&2
  exit 1
}
addresses=()
for device in "${interfaces[@]}"; do
  while IFS= read -r address; do
    [[ -z $address ]] || addresses+=("$address")
  done < <(/sbin/ifconfig "$device" inet | /usr/bin/awk '$1 == "inet" { print $2 }')
done
{
  printf '# Physical IPv4 addresses: %s\n' "${addresses[*]}"
  printf 'physical = "{ %s }"\n' "$devices"
  echo 'table <local> const { 0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 127.0.0.0/8, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16, 224.0.0.0/4, 255.255.255.255 }'
  printf 'table <tailscale> persist file "%s.tailscale"\n' "$base"
  cat <<'PF'
block drop out quick on $physical proto { tcp, udp } to any port { 53, 853, 784, 8853 }
pass out quick on $physical inet proto tcp to <tailscale> port 443 keep state
pass out quick on $physical inet proto udp to <tailscale> port 3478 keep state
pass out quick on $physical inet proto udp from any port 41641 user meandssh keep state
block drop out quick on $physical inet proto { tcp, udp } to ! <local> user != root
PF
} >"$base.next"
/sbin/pfctl -a "$anchor" -nf "$base.next"
changed=0
if ! /usr/bin/cmp -s "$base.next" "$base.rules"; then changed=1; fi
/sbin/pfctl -a "$anchor" -f "$base.next"
/sbin/pfctl -a "$anchor" -t tailscale -T replace -f "$base.tailscale"
if [[ ! -f $base.token ]]; then
  result=$(/sbin/pfctl -E 2>&1)
  token=$(printf '%s\n' "$result" | /usr/bin/awk '/Token[[:space:]]*:/ { print $NF }')
  [[ $token =~ ^[0-9]+$ ]] || {
    printf '%s\n' "$result" >&2
    exit 1
  }
  printf '%s\n' "$token" >"$base.token"
  changed=1
fi
if [[ $changed == 1 ]]; then
  # Kill locally originated IPv4 states, including root's, once per inventory change.
  # Incoming-origin SSH states survive; the global state table is never flushed.
  for address in "${addresses[@]}"; do /sbin/pfctl -k "$address"; done
fi
/bin/mv "$base.next" "$base.rules"
