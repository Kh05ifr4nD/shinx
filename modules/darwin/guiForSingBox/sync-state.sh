#!/usr/bin/env bash
set -euo pipefail
umask 077

data_dir=$1
profiles_seed=$2
subscriptions_seed=$3
acebgp_seed=$4
ikuuu_seed=$5
preferences=$6

mkdir -p "$data_dir/subscribes" "$data_dir/sing-box"
stage=$(mktemp -d "$data_dir/.nix-sync.XXXXXX")
trap 'rm -rf "$stage"' EXIT

read_json() {
  if [ -f "$1" ]; then
    yq -o=json '.' "$1"
  else
    printf '%s\n' "$2"
  fi
}

jq -e 'type == "array" and length == 2' "$profiles_seed" >/dev/null
cp "$profiles_seed" "$stage/profiles.yaml"
cp "$acebgp_seed" "$stage/acebgp.json"
if [ -f "$data_dir/subscribes/ikuuu.json" ]; then
  cp -L "$data_dir/subscribes/ikuuu.json" "$stage/ikuuu.json"
else
  cp "$ikuuu_seed" "$stage/ikuuu.json"
fi
jq -e 'type == "array"' "$stage/acebgp.json" "$stage/ikuuu.json" >/dev/null

read_json "$data_dir/user.yaml" '{}' >"$stage/user-old.json"
yq -o=json '.' "$preferences" >"$stage/preferences.json"
jq --slurpfile profiles "$stage/profiles.yaml" -s '
  {width: 1216, height: 887, githubApiToken: "", kernel: {}} * .[0] * .[1]
  | .kernel.profile = ({ID_ikuuu001: "profile-ikuuu", ID_acebgpTun01: "profile-acebgp-tun"}[.kernel.profile // ""] // .kernel.profile)
  | .kernel.profile as $selected
  | if any($profiles[0][]; .id == $selected) then . else .kernel.profile = "profile-acebgp-tun" end
' "$stage/user-old.json" "$stage/preferences.json" >"$stage/user.yaml"

read_json "$data_dir/subscribes.yaml" '[]' >"$stage/subscriptions-old.json"
jq --slurpfile old "$stage/subscriptions-old.json" \
  --slurpfile acebgp "$stage/acebgp.json" --slurpfile ikuuu "$stage/ikuuu.json" '
  def new_id:
    {ID_gfq3ngy9: "subscription-ikuuu", ID_acebgp001: "subscription-acebgp"}[.] // .;
  [ .[] as $declared
    | ([$old[0][] | select((.id | new_id) == $declared.id)][0] // {}) as $previous
    | {upload: 0, download: 0, total: 0, expire: 0, updateTime: 0}
      * $declared
      * ($previous | {upload, download, total, expire, updateTime} | with_entries(select(.value != null)))
    | .proxies = ((if .name == "acebgp" then $acebgp[0] else $ikuuu[0] end)
      | to_entries | map(.key as $index | .value as $node
        | ([$previous.proxies[]? | select(.tag == $node.tag)][0].id // null) as $previous_id
        | {id: (if $declared.name == "acebgp" then "node-acebgp-ntt"
                else $previous_id // ("node-ikuuu-" + ($index | tostring)) end),
           tag: $node.tag, type: $node.type}))
  ]
' "$subscriptions_seed" >"$stage/subscribes.yaml"

backup_dir="$data_dir/.nix-backups/$(date -u +%Y%m%dT%H%M%SZ)-$$"
replace_file() {
  local source=$1 target=$2 relative=$3
  if [ -f "$target" ] && [ ! -L "$target" ] && cmp -s "$source" "$target"; then
    return
  fi
  if [ -f "$target" ]; then
    mkdir -p "$backup_dir/$(dirname "$relative")"
    cp -pL "$target" "$backup_dir/$relative"
    chmod 600 "$backup_dir/$relative"
  fi
  chmod 600 "$source"
  mv -f "$source" "$target"
}

replace_file "$stage/profiles.yaml" "$data_dir/profiles.yaml" profiles.yaml
replace_file "$stage/subscribes.yaml" "$data_dir/subscribes.yaml" subscribes.yaml
replace_file "$stage/acebgp.json" "$data_dir/subscribes/acebgp.json" subscribes/acebgp.json
replace_file "$stage/ikuuu.json" "$data_dir/subscribes/ikuuu.json" subscribes/ikuuu.json
replace_file "$stage/user.yaml" "$data_dir/user.yaml" user.yaml

# Older generations linked the generated core configuration into SOPS as well.
if [ -L "$data_dir/sing-box/config.json" ] && [ -f "$data_dir/sing-box/config.json" ]; then
  cp -L "$data_dir/sing-box/config.json" "$stage/config.json"
  replace_file "$stage/config.json" "$data_dir/sing-box/config.json" sing-box/config.json
elif [ -L "$data_dir/sing-box/config.json" ]; then
  rm "$data_dir/sing-box/config.json"
fi
