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
  coolheadedPackages = coolheaded.packages.${system};
  codexModule = "${modulesPath}/programs/codex";
  codexHome = "${config.home.homeDirectory}/.codex";
  inherit (coolheadedPackages) zvecGrep;
  hasSafariMcp = coolheadedPackages ? safariMcp;
  llmAgents = flake.inputs.llm-agents.packages.${system};
  pick = name: llmAgents.${name} or pkgs.${name};
  agentNames = [
    "codegraph"
    "deja-vu"
    "fff-mcp"
    "rtk"
    "skills"
  ];
  telemetryOptOutEnv = {
    BROWSER_USE_DISABLE_AMBIENT_NETWORK = "1";
    DO_NOT_TRACK = "1";
    NODE_REPL_DISABLE_ANALYTICS = "1";
    OMO_CODEX_DISABLE_POSTHOG = "1";
    OMO_DISABLE_POSTHOG = "1";
    OMO_SEND_ANONYMOUS_TELEMETRY = "0";
    SPARKLE_UPDATE_INTERVAL_MINUTES = "0";
  };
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

  home.sessionVariables = {
    CODEX_HOME = codexHome;
  }
  // telemetryOptOutEnv;

  launchd.agents.codex-telemetry-opt-out = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        (lib.concatStringsSep "; " (
          lib.mapAttrsToList (
            name: value: "/bin/launchctl setenv ${lib.escapeShellArg name} ${lib.escapeShellArg value}"
          ) telemetryOptOutEnv
        ))
      ];
      RunAtLoad = true;
    };
  };

  targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    "com.openai.codex" = {
      SUAutomaticallyUpdate = false;
      SUEnableAutomaticChecks = false;
    };
    "com.openai.sky.CUAService" = {
      SUAutomaticallyUpdate = false;
      SUEnableAutomaticChecks = false;
    };
  };

  home.packages =
    map pick agentNames ++ [ zvecGrep ] ++ lib.optionals hasSafariMcp [ coolheadedPackages.safariMcp ];

  programs = {
    codex = {
      mutableSettings = true;
      package = llmAgents.codex or pkgs.codex;
      settings = {
        analytics.enabled = false;
        approval_policy = "never";
        approvals_reviewer = "auto_review";
        apps.asdk_app_6b04ee6c70188191b8285e2005e158c3.enabled = false;
        check_for_update_on_startup = false;
        features = {
          apply_patch_streaming_events = true;
          chronicle = false;
          current_time_reminder = true;
          memories = false;
          multi_agent_v2.enabled = true;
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
          };
          dejaVu = {
            args = [ "mcp" ];
            command = "deja";
          };
          fff = {
            command = "fff-mcp";
          };
          zvecGrep = {
            args = [
              "--server"
              "--stdio"
            ];
            command = "zg";
          };
        }
        // lib.optionalAttrs hasSafariMcp {
          safariMcp = {
            command = "safari-mcp";
            env.SAFARI_MCP_ALLOW_USER_TABS = "1";
          };
        };
        memories = {
          disable_on_external_context = true;
          generate_memories = false;
          max_raw_memories_for_consolidation = 32;
          use_memories = false;
        };
        model_auto_compact_token_limit = 425984;
        model_context_window = 458752;
        model_reasoning_effort = "high";
        otel = {
          exporter = "none";
          log_agent_responses = false;
          log_guardian_assessments = false;
          log_user_prompt = false;
          metrics_exporter = "none";
          trace_exporter = "none";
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
