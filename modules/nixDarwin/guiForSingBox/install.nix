{
  writeShellApplication,
  yq-go,
  coreutils,
}:
writeShellApplication {
  name = "install-gui-for-singbox";
  runtimeInputs = [
    yq-go
    coreutils
  ];
  text = ''
    umask 077
    data=$1
    templates=$2
    runtime=$3
    preferences=$4
    test -d "$runtime" && test -O "$runtime" && test ! -L "$runtime" || exit 1
    files=(profiles.yaml subscribes.yaml subscribes/acebgp.json)
    for file in "''${files[@]}"; do
      test -s "$templates/$file"
    done
    mkdir -p "$data"
    cd "$data"
    for dir in . subscribes sing-box; do
      test ! -L "$dir"
      mkdir -p "$dir"
      chmod 0700 "$dir"
    done

    # Merge GUI-owned state in RAM. Never write through a user.yaml symlink.
    test ! -L user.yaml
    tmp=$(mktemp -d "$runtime/install.XXXXXXXX")
    trap 'rm -rf "$tmp"' EXIT
    current=user.yaml
    if [[ ! -f $current ]]; then
      current="$tmp/defaults.yaml"
      printf '%s\n' '{"width":1216,"height":887,"githubApiToken":""}' > "$current"
    fi
    yq eval-all -e -o=json '
      [.] | select(length == 2 and (.[0] | tag == "!!map") and (.[1] | tag == "!!map"))
      | .[0] * .[1]
    ' "$current" "$preferences" > "$tmp/user.yaml"

    # Preserve the running kernel's configuration on first migration. The GUI
    # regenerates it before starting the kernel, including after a cold boot.
    kernel="$runtime/sing-box.json"
    test ! -L "$kernel"
    if [[ -f sing-box/config.json && ! -L sing-box/config.json ]]; then
      cp sing-box/config.json "$tmp/kernel"
      chmod 0600 "$tmp/kernel"
      mv -fT "$tmp/kernel" "$kernel"
    elif [[ ! -e $kernel ]]; then
      printf '%s\n' '{}' > "$kernel"
    fi
    test -f "$kernel"
    chmod 0600 "$kernel"

    linkFile() {
      if [[ $(readlink "$2" || true) != "$1" ]]; then
        ln -sTf "$1" "$2"
      fi
    }
    for file in "''${files[@]}"; do
      linkFile "$templates/$file" "$file"
    done
    linkFile "$kernel" sing-box/config.json
    /usr/bin/install -C -m 0600 "$tmp/user.yaml" user.yaml
  '';
}
