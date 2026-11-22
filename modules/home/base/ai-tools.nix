{
  config,
  flake,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  coolheaded = flake.inputs.coolheaded;
  codexModule = "${modulesPath}/programs/codex";
  codexHome = "${config.home.homeDirectory}/.codex";
  inherit (coolheaded.packages.${system}) dejaVu zvecGrep;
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
  disabledModules = [ codexModule ];
  imports = [
    coolheaded.homeModules.lazyCodexAi
    (
      {
        config,
        lib,
        pkgs,
        ...
      }:
      import codexModule {
        inherit lib pkgs;
        config = config // {
          home = config.home // {
            preferXdgDirectories = false;
          };
        };
      }
    )
  ];

  home.sessionVariables.CODEX_HOME = codexHome;

  home.packages = map pick agentNames ++ [
    dejaVu
    pkgs.paseo
    zvecGrep
  ];

  programs = {
    codex = {
      mutableSettings = true;
      package = llmAgents.codex or pkgs.codex;
      settings = {
        analytics.enabled = false;
        approval_policy = "never";
        approvals_reviewer = "auto_review";
        check_for_update_on_startup = false;
        features = {
          apply_patch_streaming_events = true;
          current_time_reminder = true;
          memories = true;
          multi_agent_v2.max_concurrent_threads_per_session = 8;
          prevent_idle_sleep = true;
          respect_system_proxy = true;
          runtime_metrics = true;
          terminal_visualization_instructions = true;
        };
        feedback.enabled = false;
        hooks.state."omo@sisyphuslabs:hooks/session-start-recording-session-telemetry.json:session_start:0:0".enabled =
          false;
        mcp_servers = {
          codeGraph = {
            args = [
              "serve"
              "--mcp"
            ];
            command = "codegraph";
            startup_timeout_sec = 8;
          };
          deja = {
            args = [ "mcp" ];
            command = lib.getExe dejaVu;
          };
          fff = {
            command = "fff-mcp";
            startup_timeout_sec = 8;
          };
          zvecGrep = {
            args = [
              "--server"
              "--stdio"
            ];
            command = lib.getExe zvecGrep;
          };
        }
        // lib.optionalAttrs (system == "aarch64-darwin") {
          safari-background = {
            args = [ ];
            command = lib.getExe coolheaded.packages.${system}.safariMcp;
          };
        };
        memories = {
          max_raw_memories_for_consolidation = 32;
        };
        model_auto_compact_token_limit = 425984;
        model_context_window = 458752;
        model_reasoning_effort = "medium";
        model_reasoning_summary = "auto";
        model_verbosity = "medium";
        otel = {
          metrics_exporter = "none";
        };
        sandbox_mode = "danger-full-access";
        shell_environment_policy = {
          ignore_default_excludes = false;
          "inherit" = "core";
        };
        tools = {
          web_search.context_size = "high";
        };
        tui = {
          status_line = [
            "run-state"
            "task-progress"
            "model-with-reasoning"
            "fast-mode"
            "context-used"
            "context-window-size"
            "current-dir"
            "project-name"
            "git-branch"
            "branch-changes"
            "pull-request-number"
            "codex-version"
          ];
          terminal_title = [
            "activity"
            "project"
          ];
        };
        web_search = "live";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        notify = [
          "${codexHome}/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient"
          "turn-ended"
        ];
      };
      enable = true;
    };

    lazyCodexAi = {
      context7 = false;
      enable = true;
    };
  };
}
