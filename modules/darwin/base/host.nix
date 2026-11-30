{ config, lib, ... }: {
  options.modules.host = {
    arch = lib.mkOption {
      description = "Host platform for nixpkgs.hostPlatform";
      type = lib.types.enum [ "aarch64-darwin" ];
    };
    name = lib.mkOption {
      description = "Hostname for this machine";
      type = lib.types.str;
    };
  };

  config = {
    networking.hostName = config.modules.host.name;
    networking.computerName = config.modules.host.name;
    nixpkgs.hostPlatform = config.modules.host.arch;
  };
}
