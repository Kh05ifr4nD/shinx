{ disko }:
{
  config,
  extendModules,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.disko) devices;
  diskMiB = disk: 1024 * lib.toInt (lib.removeSuffix "G" disk.imageSize);
  keyHome = config.sops.gnupg.home;
  secrets = "/persist/test.yaml";
in
{
  # Disko supplies the install/boot cycle. Its default 4 GiB disks cannot hold this VG.
  system.build.installTest = lib.mkForce (
    disko.lib.testLib.makeDiskoTest {
      disko-config.disko.devices = devices;
      efi = config.disko.tests.efi;
      inherit extendModules pkgs;
      extraInstallerConfig = {
        environment.systemPackages = with pkgs; [
          gnupg
          jq
          openssh
          sops
        ];
        # The test shell normally sends SIGHUP, which reloads gpg-agent instead of stopping it.
        systemd.services.backdoor.serviceConfig.KillSignal = lib.mkForce "SIGTERM";
        virtualisation.emptyDiskImages = lib.mkForce (map diskMiB (lib.attrValues devices.disk));
      };
      extraSystemConfig = {
        sops = {
          defaultSopsFile = lib.mkForce secrets;
          validateSopsFiles = false;
        };
        systemd.network.networks."10-uplink" = lib.mkForce {
          address = [ "192.0.2.1/24" ];
          matchConfig.Name = "eth0";
        };
      };
      extraTestScript = ''
        # Disko shares /nix/store via 9p. Only the installed profile crosses the disk boundary.
        machine.succeed(
            "findmnt -n -t tmpfs /",
            "findmnt -n -t xfs /persist",
            "test /nix -ef /persist/nix",
            "test /nix/var/nix/profiles/system -ef /run/current-system",
        )
        for unit in ("sshd.service", "sing-box.service"):
            machine.wait_for_unit(unit)
      '';
      name = config.networking.hostName;
      # Model --extra-files with a disposable recipient and all three required secrets.
      postDisko = ''
        machine.succeed("""
          set -euo pipefail
          export GNUPGHOME=/mnt${keyHome}
          install -dm700 "$GNUPGHOME"
          gpg --batch --passphrase "" --quick-generate-key "VM test" nistp521 cert 0
          recipient=$(gpg --list-keys --with-colons | awk -F: '$1 == "fpr" { print $10; exit }')
          gpg --batch --passphrase "" --quick-add-key "$recipient" nistp521 encr 0
          ssh-keygen -q -t ecdsa -b 521 -N "" -f /tmp/host
          jq -n --rawfile key /tmp/host '{sshHostKey: $key, rootPasswordHash: "!", singBoxConfig: "{}"}' |
            sops encrypt --pgp "$recipient" --input-type json --output-type yaml /dev/stdin >/mnt${secrets}
          gpgconf --kill all
        """)
      '';
      testMode = "direct";
    }
  );
}
