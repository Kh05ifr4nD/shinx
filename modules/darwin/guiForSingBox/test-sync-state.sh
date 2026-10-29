#!/usr/bin/env bash
set -euo pipefail
umask 077
sync_script=$(cd "$(dirname "$0")" && pwd)/sync-state.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/seeds" "$work/data/subscribes" "$work/old"

printf '%s\n' '[{"id":"profile-ikuuu"},{"id":"profile-acebgp-tun"}]' >"$work/seeds/profiles.json"
printf '%s\n' '[{"id":"subscription-ikuuu","name":"ikuuu","type":"Http"},{"id":"subscription-acebgp","name":"acebgp","type":"Manual"}]' >"$work/seeds/subscriptions.json"
printf '%s\n' '[{"tag":"ACEBGP","type":"vless","uuid":"secret"}]' >"$work/seeds/acebgp.json"
printf '%s\n' '[{"tag":"stale-bootstrap","type":"shadowsocks"}]' >"$work/seeds/ikuuu.json"
printf '%s\n' '{"lang":"zh","kernel":{"branch":"alpha"}}' >"$work/seeds/preferences.yaml"

# Existing mutable state is newer than the bootstrap snapshot.
printf '%s\n' '[{"tag":"updated-node","type":"shadowsocks","password":"keep"}]' >"$work/old/ikuuu.json"
ln -s "$work/old/ikuuu.json" "$work/data/subscribes/ikuuu.json"
printf '%s\n' '{"width":1440,"height":900,"githubApiToken":"keep-token","kernel":{"profile":"ID_ikuuu001","main":{"args":["custom"]}}}' >"$work/old/user.yaml"
ln -s "$work/old/user.yaml" "$work/data/user.yaml"
printf '%s\n' '[{"id":"ID_gfq3ngy9","download":123,"expire":456,"updateTime":789,"proxies":[{"id":"keep-node-id","tag":"updated-node","type":"shadowsocks"}]}]' >"$work/old/subscribes.yaml"
ln -s "$work/old/subscribes.yaml" "$work/data/subscribes.yaml"

sync_state() {
  bash "$sync_script" "$1" "$work/seeds/profiles.json" "$work/seeds/subscriptions.json" \
    "$work/seeds/acebgp.json" "$work/seeds/ikuuu.json" "$work/seeds/preferences.yaml"
}
sync_state "$work/data"
cmp "$work/old/ikuuu.json" "$work/data/subscribes/ikuuu.json"
jq -e '.width == 1440 and .height == 900 and .githubApiToken == "keep-token" and .kernel.profile == "profile-ikuuu" and .kernel.main.args == ["custom"] and .kernel.branch == "alpha"' "$work/data/user.yaml" >/dev/null
jq -e '.[0].download == 123 and .[0].expire == 456 and .[0].updateTime == 789 and .[0].proxies[0].id == "keep-node-id" and .[0].proxies[0].tag == "updated-node" and (.[1].proxies[0] | keys == ["id","tag","type"])' "$work/data/subscribes.yaml" >/dev/null
for file in profiles.yaml subscribes.yaml user.yaml subscribes/acebgp.json subscribes/ikuuu.json; do
  test ! -L "$work/data/$file"
done
before=$(find "$work/data/.nix-backups" -type f | wc -l)
sync_state "$work/data"
test "$before" = "$(find "$work/data/.nix-backups" -type f | wc -l)"
printf '%s\n' 'PASS: legacy migration preserves state and is idempotent'

# A subsequent subscription update remains authoritative on the next activation.
printf '%s\n' '[{"tag":"another-update","type":"shadowsocks","password":"new"}]' >"$work/data/subscribes/ikuuu.json"
sync_state "$work/data"
jq -e '.[0].tag == "another-update"' "$work/data/subscribes/ikuuu.json" >/dev/null
jq -e '.[0].proxies[0].tag == "another-update" and .[0].download == 123' "$work/data/subscribes.yaml" >/dev/null
printf '%s\n' 'PASS: subsequent updates survive reactivation'

sync_state "$work/fresh"
cmp "$work/seeds/ikuuu.json" "$work/fresh/subscribes/ikuuu.json"
jq -e '.kernel.profile == "profile-acebgp-tun" and .kernel.branch == "alpha"' "$work/fresh/user.yaml" >/dev/null
printf '%s\n' 'PASS: fresh installation bootstraps both subscriptions'

cp "$work/data/profiles.yaml" "$work/profiles-before.json"
printf '%s\n' '{broken' >"$work/data/subscribes/ikuuu.json"
if sync_state "$work/data" 2>/dev/null; then
  printf '%s\n' 'FAIL: malformed mutable state was accepted' >&2
  exit 1
fi
cmp "$work/profiles-before.json" "$work/data/profiles.yaml"
printf '%s\n' 'PASS: invalid input fails before replacing runtime files'
