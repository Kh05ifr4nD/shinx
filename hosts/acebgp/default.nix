{ inputs }: { config, modulesPath, ... }: {
  boot = {
    initrd.availableKernelModules = [
      "virtio_blk"
      "virtio_net"
      "virtio_pci"
    ];
    kernelPackages = inputs.nix-cachyos-kernel.legacyPackages.x86_64-linux.linuxPackages-cachyos-server;
    kernelParams = [
      "console=tty0"
      "console=ttyS0,115200n8"
    ];
    loader.grub = {
      configurationLimit = 4;
      enable = true;
    };
  };

  imports = [
    (modulesPath + "/profiles/minimal.nix")
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.default
    inputs.sops-nix.nixosModules.sops
    ./disko.nix
    (import ./installTest.nix { inherit (inputs) disko; })
    ./preservation.nix
    ./proxy.nix
  ];

  networking = {
    useDHCP = false;
    useNetworkd = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  services = {
    openssh = {
      authorizedKeysInHomedir = false;
      enable = true;
      generateHostKeys = false;
      hostKeys = [
        {
          bits = 521;
          path = config.sops.secrets.sshHostKey.path;
          type = "ecdsa";
        }
      ];
      ports = [ 53214 ];
      settings = {
        KbdInteractiveAuthentication = false;
        KexAlgorithms = [ "ecdh-sha2-nistp521" ];
        PasswordAuthentication = false;
        PermitRootLogin = "prohibit-password";
        PubkeyAcceptedAlgorithms = "ecdsa-sha2-nistp521";
      };
    };
    qemuGuest.enable = true;
    resolved.settings.Resolve = {
      LLMNR = false;
      MulticastDNS = false;
    };
  };

  sops = {
    age.sshKeyPaths = [ ];
    defaultSopsFile = ../../secrets/acebgp.yaml;
    # The installer activates the system before initrd can mount preserved directories.
    gnupg.home = "/persist/var/lib/osd-sops";
    gnupg.sshKeyPaths = [ ];
    secrets = {
      rootPasswordHash.neededForUsers = true;
      singBoxConfig.restartUnits = [ "sing-box.service" ];
      sshHostKey.restartUnits = [ "sshd.service" ];
    };
  };
  system.stateVersion = "26.11";

  systemd.network.networks."10-uplink" = {
    address = [ "192.220.16.113/24" ];
    dns = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    matchConfig.MACAddress = "f4:0d:60:00:3b:80";
    routes = [ { Gateway = "192.220.16.254"; } ];
  };
  users = {
    mutableUsers = false;
    users.root = {
      hashedPasswordFile = config.sops.secrets.rootPasswordHash.path;
      openssh.authorizedKeys.keyFiles = [ ./operator.pub ];
    };
  };
}
