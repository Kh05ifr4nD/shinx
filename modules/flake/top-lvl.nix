{
  config,
  inputs,
  lib,
  self,
  ...
}:
let
  mapAttrsMaybe =
    f: attrs:
    lib.pipe attrs [
      (lib.mapAttrsToList f)
      (builtins.filter (x: x != null))
      builtins.listToAttrs
    ];

  forAllNixFiles =
    dir: f:
    if builtins.pathExists dir then
      lib.pipe dir [
        builtins.readDir
        (mapAttrsMaybe (
          fn: type:
          if type == "regular" then
            let
              name = lib.removeSuffix ".nix" fn;
            in
            if name != fn then lib.nameValuePair name (f "${dir}/${fn}") else null
          else if type == "directory" && builtins.pathExists "${dir}/${fn}/default.nix" then
            lib.nameValuePair fn (f "${dir}/${fn}")
          else
            null
        ))
      ]
    else
      { };

  specialArgs.flake = { inherit config inputs self; };

  homeModuleCommon = { config, pkgs, ... }: {
    home.homeDirectory = lib.mkDefault "/${
      if pkgs.stdenv.hostPlatform.isDarwin then "Users" else "home"
    }/${config.home.username}";
  };

  nixSettings.nix.settings.experimental-features = lib.mkDefault [
    "nix-command"
    "flakes"
  ];

  homeManagerModule = hmModule: {
    imports = [ hmModule ];
    home-manager = {
      extraSpecialArgs = specialArgs;
      sharedModules = [ homeModuleCommon ];
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };

  mkSystem =
    build: hmModule:
    {
      home-manager ? false,
    }:
    mod:
    build {
      inherit specialArgs;
      modules = [
        "${inputs.nixos-unified}/nix/modules/configurations"
        nixSettings
        mod
      ]
      ++ lib.optional home-manager (homeManagerModule hmModule);
    };

  mkLinuxSystem = mkSystem inputs.nixpkgs.lib.nixosSystem inputs.home-manager.nixosModules.home-manager;

  mkDarwinSystem = mkSystem inputs.nix-darwin.lib.darwinSystem inputs.home-manager.darwinModules.home-manager;

  mkHomeConfiguration =
    pkgs: mod:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        inherit (pkgs.stdenv.hostPlatform) system;
        config = pkgs.config // {
          allowUnfree = true;
        };
        inherit (pkgs) overlays;
      };
      extraSpecialArgs = specialArgs;
      modules = [
        homeModuleCommon
        mod
      ];
    };
in
{
  imports = with inputs; [
    git-hooks-nix.flakeModule
    treefmt-nix.flakeModule
  ];

  flake = {
    darwinConfigurations = forAllNixFiles "${self}/configurations/darwin" (mkDarwinSystem {
      home-manager = true;
    });

    darwinModules = forAllNixFiles "${self}/modules/darwin" lib.id;

    lib.shinx = {
      inherit
        mkDarwinSystem
        mkHomeConfiguration
        mkLinuxSystem
        specialArgs
        ;
      homeModules = forAllNixFiles "${self}/modules/home" lib.id;
    };

    nixosConfigurations = forAllNixFiles "${self}/configurations/nixos" (mkLinuxSystem {
      home-manager = true;
    });

    nixosModules = forAllNixFiles "${self}/modules/nixos" lib.id;

    overlays = forAllNixFiles "${self}/overlays" (fn: import fn specialArgs);
  };

  perSystem =
    {
      inputs',
      pkgs,
      self',
      system,
      ...
    }:
    let
      localPackages = forAllNixFiles "${self}/packages" (fn: pkgs.callPackage fn { });
      rawActivate = import "${inputs.nixos-unified}/activate" {
        inherit
          inputs'
          lib
          pkgs
          self
          system
          ;
      };
      activate =
        if pkgs.stdenv.hostPlatform.isDarwin then
          pkgs.runCommand "activate" { inherit (rawActivate) meta; } ''
            mkdir -p $out
            cp -R ${rawActivate}/. $out/
            chmod -R u+w $out
            # macOS already provides hostname; nixos-rebuild is only needed by Linux activate outputs.
            substituteInPlace $out/bin/activate.nu \
              --replace-fail '"${pkgs.nixos-rebuild}/bin",' "" \
              --replace-fail ',"${pkgs.hostname}/bin"' ""
          ''
        else
          rawActivate;
    in
    {
      legacyPackages.homeConfigurations = forAllNixFiles "${self}/configurations/home" (
        mkHomeConfiguration pkgs
      );

      packages =
        (lib.filterAttrs (_: pkg: lib.meta.availableOn pkgs.stdenv.hostPlatform pkg) localPackages)
        // {
          inherit activate;
          default = self'.packages.activate;
          update = pkgs.writeShellApplication {
            name = "update-main-flake-inputs";
            meta.description = "Update the primary flake inputs";
            text = ''
              nix flake update nixpkgs home-manager
            '';
          };
        };
    };
}
