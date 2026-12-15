{
  inputs,
  loginEnvironmentAgent,
  settings,
}:
{ lib, pkgs, ... }:
let
  hasMinerU = minerU.package != null;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

  minerU = {
    aliases = {
      mineru-parse = ''mineru-kit parse --remote-url "${minerU.remoteUrl}" --tier advanced'';
      mineru-webui = ''mineru-kit webui --api-url "${minerU.remoteUrl}"'';
    };

    config = {
      log.level = "warning";
      model = {
        onnx_device = if isDarwin then "cpu" else "auto";
        small_backend = "auto";
        source = "auto";
        vlm = {
          engine = if system == "aarch64-darwin" then "mlx" else "auto";
          http_timeout = 600;
          max_concurrency = 32;
        };
      };
      render.latex_delimiters = {
        display = {
          left = "$$";
          right = "$$";
        };
        inline = {
          left = "$";
          right = "$";
        };
      };
    };

    env = {
      MINERU_API_URL = minerU.remoteUrl;
      MINERU_TELEMETRY_DISABLED = "1";
    };

    package = inputs.coolheaded.packages.${system}.minerU or null;
    remoteUrl = "http://[${settings.tailnetIPv6.nsecSev}]:8002";
  };

  system = pkgs.stdenv.hostPlatform.system;
  yamlFormat = pkgs.formats.yaml { };
in
{
  home = {
    file.".mineru/config.yaml" = lib.mkIf hasMinerU {
      source = yamlFormat.generate "mineru-config.yaml" minerU.config;
    };
    packages = [ pkgs.python3Packages.pymupdf ] ++ lib.optional hasMinerU minerU.package;
    sessionVariables = lib.mkIf hasMinerU minerU.env;
  };

  launchd.agents.mineru-env = lib.mkIf (hasMinerU && isDarwin) (loginEnvironmentAgent minerU.env);

  programs = lib.mkIf hasMinerU {
    codex.settings.shell_environment_policy.set = minerU.env;
    nushell.shellAliases = minerU.aliases;
    zsh.envExtra = lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: command: "alias -- ${name}=${lib.escapeShellArg command}") minerU.aliases
    );
  };
}
