{ lib, flake, ... }:
let
  inherit (flake.config) user;
in
{
  home = {
    stateVersion = lib.mkDefault "26.05";
    preferXdgDirectories = true;
    username = user.name;
  };

  imports = with builtins; map (f: ./${f}) (filter (f: f != "default.nix") (attrNames (readDir ./.)));
  xdg.enable = true;
}
