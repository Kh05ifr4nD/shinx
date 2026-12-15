{ inputs, settings }:
{ den, lib, ... }:
let
  agentArgs = { inherit inputs loginEnvironmentAgent settings; };
  loginEnvironmentAgent = vars: {
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        (lib.concatStringsSep "; " (
          lib.mapAttrsToList (
            key: value:
            lib.escapeShellArgs [
              "/bin/launchctl"
              "setenv"
              key
              value
            ]
          ) vars
        ))
      ];
      RunAtLoad = true;
    };
    enable = true;
  };
in
{
  den.aspects = {
    ai.homeManager.imports = [
      (import ./ai/aiTools.nix agentArgs)
      (import ./ai/oh-my-pi.nix inputs)
    ];
    console.homeManager = {
      imports = [
        ./console/shell
        inputs.nix-index-database.homeModules.default
      ];
      programs.zoxide.enable = true;
      xdg.enable = true;
    };
    development.homeManager.imports = [
      (import ./development/git.nix settings.user)
      ./development/gpg.nix
      ./development/podman.nix
      ./development/ssh.nix
      ./development/tools.nix
      (import ./development/vsCode.nix inputs)
    ];
    documents.homeManager = import ./documents agentArgs;
    server = {
      homeManager.programs.home-manager.enable = true;
      includes = [ den.aspects.console ];
    };
    tex.homeManager = ./tex.nix;
    workstation = {
      homeManager = { pkgs, ... }: {
        home = {
          preferXdgDirectories = true;
          sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin settings.proxyEnv;
        };
        imports = [
          ./workstation/cli
          ./workstation/font.nix
          ./workstation/nix.nix
          ./workstation/terminal.nix
        ];
      };
      includes = with den.aspects; [
        ai
        console
        development
        documents
      ];
    };
  };
}
