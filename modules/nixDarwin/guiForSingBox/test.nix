{
  callPackage,
  jq,
  lib,
  runCommand,
  templates,
}:
let
  installer = lib.getExe (callPackage ./install.nix { });
  single =
    name:
    let
      items = builtins.fromJSON templates."gui-for-singbox/${name}".content;
    in
    assert builtins.length items == 1;
    builtins.head items;
  profile = single "profiles.yaml";
  subscription = single "subscribes.yaml";
  node = single "subscribes/acebgp.json";
in
assert subscription.type == "Manual" && subscription.path == "data/subscribes/acebgp.json";
assert
  subscription.proxies == [
    {
      id = "node-acebgp-ntt";
      inherit (node) tag type;
    }
  ];
assert lib.any (p: p.type == "Subscription" && p.id == subscription.id)
  (lib.head profile.outbounds).outbounds;
runCommand "gui-for-singbox" { nativeBuildInputs = [ jq ]; } ''
  mkdir -m 700 runtime
  mkdir -p templates/subscribes
  cp ${templates."gui-for-singbox/profiles.yaml".file} templates/profiles.yaml
  cp ${templates."gui-for-singbox/subscribes.yaml".file} templates/subscribes.yaml
  cp ${templates."gui-for-singbox/subscribes/acebgp.json".file} templates/subscribes/acebgp.json
  installConfig() {
    ${installer} "$PWD/data" "$PWD/templates" "$PWD/runtime" ${../../../hosts/appleA3448/guiForSingBox/preferences.yaml}
  }
  installConfig
  jq -e --slurpfile profiles data/profiles.yaml '.kernel.profile == $profiles[0][0].id' data/user.yaml
  printf 'width: 999\nkernel:\n  profile: stale\n  port: 1234\n' > data/user.yaml
  printf 'runtime\n' > data/sing-box/config.json
  rm data/subscribes/acebgp.json
  printf '[]' > data/subscribes/acebgp.json
  rm data/sing-box/config.json
  printf 'existing kernel\n' > data/sing-box/config.json
  installConfig
  jq -e '.width == 999 and .kernel.port == 1234 and .kernel.profile == "profile-acebgp-tun"' data/user.yaml
  for f in profiles.yaml subscribes.yaml subscribes/acebgp.json; do
    test "$(readlink "data/$f")" = "$PWD/templates/$f"
    cmp "data/$f" "templates/$f"
  done
  test "$(readlink data/sing-box/config.json)" = "$PWD/runtime/sing-box.json"
  grep -qx 'existing kernel' runtime/sing-box.json
  printf 'regenerated\n' > data/sing-box/config.json
  test "$(stat -c '%a' runtime/sing-box.json)" = 600
  test "$(stat -c '%a' data/user.yaml)" = 600
  snapshot() { stat -c '%n %i %a' data/*.yaml data/subscribes/*.json data/sing-box/config.json; }
  snapshot > before
  installConfig
  snapshot | diff -u before -
  grep -qx regenerated runtime/sing-box.json
  rm runtime/sing-box.json
  printf 'cold boot\n' > data/sing-box/config.json
  grep -qx 'cold boot' runtime/sing-box.json
  mv templates/profiles.yaml templates/away
  if installConfig 2>/dev/null; then exit 1; fi
  mv templates/away templates/profiles.yaml
  snapshot | diff -u before -
  printf 'broken: [' > data/user.yaml
  if installConfig 2>/dev/null; then exit 1; fi
  grep -Fqx 'broken: [' data/user.yaml
  test -z "$(find runtime -name 'install.*' -print)"
  touch "$out"
''
