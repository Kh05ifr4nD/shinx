{
  den,
  inputs,
  lib,
  ...
}:
let
  appleA3448 = import ../hosts/appleA3448 args;
  args = { inherit inputs settings; };
  inherit (settings.user) name;
  nixCache.nix.settings = {
    extra-trusted-public-keys = [
      "cache-nix.kh05ifr4nd.cc-1:cdH3k6L7Oi9dP2PnSQhSu+VPaI+zEf/2CLiO3db3S7E="
    ];
    filetransfer-retry-attempts = 2;
    narinfo-cache-negative-ttl = 15 * 60;
    substituters = lib.mkBefore [
      "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store?priority=20"
      "https://cache-nix.kh05ifr4nd.cc?priority=41"
    ];
  };
  nixDefaults.nix.settings.experimental-features = lib.mkDefault [
    "flakes"
    "nix-command"
  ];
  settings = import ../settings.nix { inherit lib; };
in
{
  den = {
    aspects = {
      acebgp.nixos = import ../hosts/acebgp { inherit inputs; };
      appleA3448 = {
        darwin = {
          home-manager = {
            backupFileExtension = "backup";
            useGlobalPkgs = true;
            useUserPackages = true;
          };
          imports = [ appleA3448.darwin ];
        };
        includes = with den.aspects; [
          base
          font
          guiForSingBox
          homebrew
          sops
        ];
      };
      base = {
        darwin = nixCache;
        nixos = nixCache;
      };
      "${name}@appleA3448" = {
        inherit (appleA3448) homeManager;
        includes = [ den.aspects.workstation ];
      };
      "${name}@nsecSev" = {
        homeManager = ../homes + "/${name}@nsecSev";
        includes = [ den.aspects.server ];
      };
    };
    default = {
      darwin = nixDefaults;
      homeManager.home.stateVersion = lib.mkDefault "26.05";
      includes = [
        den.batteries.define-user
        den.batteries.hostname
      ];
      nixos = nixDefaults;
    };

    homes.x86_64-linux."${name}@nsecSev" = { };
    hosts = {
      aarch64-darwin.appleA3448.users.${name}.classes = [ "homeManager" ];
      x86_64-linux.acebgp = { };
    };

    migrations.user-host-content.acknowledged = true;
  };

  imports = [
    (import ../modules/homeManager args)
    (import ../modules/nixDarwin args)
    (import ../modules/nixos args)
  ];
}
