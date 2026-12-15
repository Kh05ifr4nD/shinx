{ inputs, settings }:
{ config, pkgs, ... }:
let
  macBrightnessctl = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mac-brightnessctl;
  inherit (settings) user;
in
{
  environment.systemPackages = with pkgs; [
    age
    bat
    curl
    eza
    fd
    git
    jq
    macBrightnessctl
    mas
    nh
    nix-output-monitor
    nvd
    sops
    tree
    unzip
    wget
    xz
  ];

  imports = [
    (import ./appearance.nix user)
    ./battery.nix
    ./display.nix
    ./locale.nix
    (import ./nix.nix settings)
    (import ./session.nix { inherit macBrightnessctl user; })
    ./softwareUpdate.nix
  ];

  networking.computerName = config.networking.hostName;
  security.pam.services.sudo_local.touchIdAuth = true;

  system = {
    primaryUser = user.name;
    stateVersion = 6;
  };
}
