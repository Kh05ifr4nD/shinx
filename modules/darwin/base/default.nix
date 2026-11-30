{ flake, pkgs, ... }:

let
  inherit (flake.config) user;
  macBrightnessctl = pkgs.callPackage (flake.inputs.self + /packages/mac-brightnessctl) { };
in
{
  imports = with builtins; map (f: ./${f}) (filter (f: f != "default.nix") (attrNames (readDir ./.)));

  environment = {
    systemPackages = with pkgs; [
      age
      bat
      curl
      eza
      fd
      git
      jq
      macBrightnessctl
      nh
      nix-output-monitor
      nvd
      sops
      tree
      unzip
      wget
      xz
    ];
    variables.EDITOR = "hx";
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  system = {
    primaryUser = user.name;
    stateVersion = 6;
  };

  users.users.${user.name}.home = "/Users/${user.name}";
}
