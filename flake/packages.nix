{
  den,
  lib,
  self,
  ...
}:
{
  perSystem =
    { pkgs, system, ... }:
    let
      darwinPackages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        mac-brightnessctl = pkgs.callPackage ../packages/mac-brightnessctl { };
        tailscale-utun = pkgs.callPackage ../packages/tailscale-utun { };
      };
      homes = den.homes.${system} or { };
      hosts = den.hosts.${system} or { };
      launchers = den.lib.nh.denPackages { fromPath = toString self; } pkgs;
      localCommand = key: lib.getExe launchers.${lib.strings.sanitizeDerivationName key};
      reserved = builtins.intersectAttrs (darwinPackages // { default = null; }) launchers;
      select =
        targets:
        lib.concatMapStringsSep "\n" (
          key: ''${lib.escapeShellArg key}) exec ${localCommand key} "$@" ;;''
        ) (lib.attrNames targets);
      targetCount = targets: lib.length (lib.concatMap lib.attrNames (lib.attrValues targets));
    in
    {
      packages =
        assert lib.assertMsg (
          lib.length (lib.attrNames launchers) == targetCount den.hosts + targetCount den.homes
        ) "osd: duplicate Den launcher name after normalization";
        assert lib.assertMsg (
          reserved == { }
        ) "osd: reserved Den launcher name: ${lib.concatStringsSep ", " (lib.attrNames reserved)}";
        launchers
        // darwinPackages
        // lib.optionalAttrs (hosts != { } || homes != { }) {
          default = pkgs.writeShellApplication {
            name = "osd";
            text = ''
              host=$(hostname -s)
              case "$host" in
                ${select hosts}
              esac
              user=$(id -un)
              case "$user@$host" in
                ${select homes}
              esac
              echo "No osd target for $user@$host on ${system}" >&2
              exit 1
            '';
          };
        };
    };
}
