{ inputs, settings }:
let
  inherit (settings.user) name;
in
{
  den.aspects = {
    base.nixos = { lib, pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        curl
        unzip
        wget
        xz
      ];
      i18n.defaultLocale = "en_US.UTF-8";
      imports = [
        ./base/font.nix
        ./base/nix.nix
        inputs.nix-ld.nixosModules.nix-ld
      ];
      nix.settings = {
        allowed-users = [ name ];
        trusted-users = [ name ];
      };
      programs.nix-ld.dev.enable = true;
      time.timeZone = "America/New_York";
      users.users.${name} = {
        extraGroups = lib.mkBefore [ "wheel" ];
        isNormalUser = true;
        shell = pkgs.nushell;
      };
    };

    hardware.nixos = ./hardware.nix;

    network.nixos = { config, lib, ... }: {
      networking = {
        firewall.enable = true;
        networkmanager.enable = lib.mkDefault (!config.networking.useNetworkd);
      };
      users.users.${name}.extraGroups = lib.mkIf config.networking.networkmanager.enable [
        "networkmanager"
      ];
    };
    sshServer.nixos = ./sshServer.nix;
  };

  den.default.nixos = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ghostty.terminfo ];
    imports = [ inputs.nix-index-database.nixosModules.default ];
  };
}
