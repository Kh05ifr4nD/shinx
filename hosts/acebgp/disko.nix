{ config, pkgs, ... }:
let
  pv = {
    type = "lvm_pv";
    vg = "vg";
  };
  root = config.disko.rootMountPoint;
  store = config.fileSystems."/nix".device;
in
{
  disko = {
    devices = {
      disk = {
        boot = {
          content = {
            partitions = {
              bios = {
                size = "1M";
                type = "EF02";
              };
              boot = {
                content = {
                  format = "ext4";
                  mountpoint = "/boot";
                  type = "filesystem";
                };
                label = "boot";
                size = "1G";
              };
              root = {
                content = pv;
                size = "100%";
                type = "8E00";
              };
            };
            type = "gpt";
          };
          device = "/dev/vda";
          imageName = "system";
          imageSize = "20G";
          type = "disk";
        };
        data = {
          content = pv;
          device = "/dev/vdb";
          imageSize = "20G";
          type = "disk";
        };
      };
      lvm_vg.vg = {
        lvs.persist = {
          content = {
            format = "xfs";
            mountOptions = [ "noatime" ];
            mountpoint = "/persist";
            # Disko unmounts nodev binds after /persist. Keep the pair together.
            postMountHook = ''
              mkdir -p ${root}${store} ${root}/nix
              test ${root}/nix -ef ${root}${store} || mount --bind ${root}${store} ${root}/nix
            '';
            preUnmountHook = ''
              if test ${root}/nix -ef ${root}${store}; then umount ${root}/nix; fi
            '';
            type = "filesystem";
          };
          # Keep 6 GiB of the 39,928 MiB VG available for swap and future growth.
          size = "33784M";
        };
        lvs.swap = {
          content = {
            randomEncryption.keySize = 512;
            type = "swap";
          };
          size = "4096M";
        };
        type = "lvm_vg";
      };
      nodev."/" = {
        fsType = "tmpfs";
        mountOptions = [
          "mode=755"
          "size=384M"
        ];
      };
    };
    imageBuilder = {
      extraRootModules = [
        "dm_mod"
        "xfs"
      ];
      imageFormat = "qcow2";
      useVirtualDevices = false;
    };
    memSize = 2048;
  };

  fileSystems."/nix" = {
    depends = [ "/persist" ];
    device = "/persist/nix";
    fsType = "none";
    options = [ "bind" ];
  };
  fileSystems."/persist".neededForBoot = true;

  services.fstrim.enable = false;
  systemd.services.xfs-check = {
    description = "Check XFS metadata on /persist";
    serviceConfig = {
      ExecStart = "${pkgs.xfsprogs.bin}/bin/xfs_scrub -n -k -b /persist";
      IOSchedulingClass = "idle";
      Nice = 19;
      Type = "oneshot";
    };
    startAt = "monthly";
    unitConfig.ConditionPathIsMountPoint = "/persist";
  };
  systemd.timers.xfs-check.timerConfig = {
    Persistent = true;
    RandomizedDelaySec = "2h";
  };
}
