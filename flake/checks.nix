{
  den,
  lib,
  self,
  ...
}:
let
  build = {
    darwin = host: (outputOf host).system;
    homeManager = home: (outputOf home).activationPackage;
    nixos = host: (outputOf host).config.system.build.toplevel;
  };
  outputOf = entity: lib.getAttrFromPath entity.intoAttr self;
in
{
  perSystem =
    {
      pkgs,
      self',
      system,
      ...
    }:
    let
      homes = den.homes.${system} or { };
      hosts = den.hosts.${system} or { };
    in
    {
      checks =
        lib.optionalAttrs (hosts ? appleA3448) {
          guiForSingBox = pkgs.callPackage ../modules/nixDarwin/guiForSingBox/test.nix {
            inherit ((outputOf hosts.appleA3448).config.sops) templates;
          };
        }
        // lib.optionalAttrs (self'.packages ? default) { launcher = self'.packages.default; }
        // lib.concatMapAttrs (
          name: host:
          let
            framework = if host.class == "darwin" then "nixDarwin" else host.class;
            systemBuild = (outputOf host).config.system.build;
          in
          {
            "${framework}-${name}" = build.${host.class} host;
          }
          // lib.optionalAttrs (host.class == "nixos" && systemBuild ? installTest) {
            "install-${name}" = systemBuild.installTest;
          }
        ) hosts
        // lib.mapAttrs' (
          name: home: lib.nameValuePair "homeManager-${name}" (build.homeManager home)
        ) homes;
    };
}
