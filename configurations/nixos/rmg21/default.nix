{ flake, ... }:

let
  inherit (flake) inputs;
  inherit (inputs) self;
in
{
  imports =
    with builtins;
    map (f: ./${f}) (filter (f: f != "default.nix") (attrNames (readDir ./.)))
    ++ (with self.nixosModules; [
      audio
      base
      bluetooth
      fcitx5
      gui
      hardware
      kmscon
      kde
      network
      nvidia
    ]);
  modules = {
    home = {
      imports = with self.lib.shinx.homeModules; [
        apps
        gui
      ];
      stateVersion = "25.05";
    };
    host = {
      arch = "x86_64-linux";
      name = baseNameOf ./.;
    };
  };
  system.stateVersion = "25.05";
}
