{
  config,
  flake,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  coolheaded = flake.inputs.coolheaded;
  inherit (coolheaded.packages.${system}) cass zvecGrep;
  cassDataDir = "${config.xdg.dataHome}/coding-agent-search";
  llmAgents = flake.inputs.llm-agents.packages.${system};
  # nixpkgs publishes Cursor's CLI as cursor-cli; llm-agents.nix calls it cursor-agent.
  nixpkgsName = {
    cursor-agent = "cursor-cli";
  };
  pick = name: llmAgents.${name} or pkgs.${nixpkgsName.${name} or name};
  agentNames = [
    "codegraph"
    "cursor-agent"
    "fff-mcp"
    "rtk"
    "skills"
  ];
in
{
  home.packages = map pick agentNames ++ [
    cass
    pkgs.paseo
    zvecGrep
  ];
  home.sessionVariables.CASS_DATA_DIR = cassDataDir;

  launchd.agents = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    cass-incremental = {
      enable = true;
      config = {
        ProgramArguments = [
          (lib.getExe cass)
          "--color=never"
          "schedule"
          "run"
          "--job"
          "incremental"
          "--data-dir"
          cassDataDir
          "--json"
        ];
        StartInterval = 3600;
        Nice = 15;
        EnvironmentVariables.CASS_INDEX_NO_PROGRESS_EVENTS = "1";
        StandardOutPath = "${cassDataDir}/schedule/incremental.log";
        StandardErrorPath = "${cassDataDir}/schedule/incremental.log";
      };
    };
  };

}
