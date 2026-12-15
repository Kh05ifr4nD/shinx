{
  boot.kernelParams = [
    "systemd.condition_first_boot=no"
    "systemd.machine_id=firmware"
  ];

  preservation = {
    enable = true;
    preserveAt."/persist" = {
      directories = [
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        "/var/lib/systemd/timers"
      ];
      files = [
        {
          configureParent = true;
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
        }
      ];
    };
  };

  services.journald.settings.Journal = {
    RuntimeMaxUse = "128M";
    Storage = "volatile";
  };

  systemd.tmpfiles.rules = [ "z /persist 0700 root root -" ];
}
