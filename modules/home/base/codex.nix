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
  inherit (coolheaded.packages.${system}) cass;
  cassDataDir = "${config.xdg.dataHome}/coding-agent-search";
in
{
  imports = [ coolheaded.homeModules.lazyCodexAi ];

  programs = {
    codex = {
      package = flake.inputs.llm-agents.packages.${system}.codex or pkgs.codex;
      settings = {
        analytics.enabled = false;
        approval_policy = "never";
        approvals_reviewer = "auto_review";
        check_for_update_on_startup = false;
        features = {
          apply_patch_streaming_events = true;
          current_time_reminder = true;
          memories = true;
          multi_agent = null;
          multi_agent_v2.max_concurrent_threads_per_session = 512;
          plugin_hooks = null;
          prevent_idle_sleep = true;
          respect_system_proxy = true;
          runtime_metrics = true;
          terminal_visualization_instructions = true;
        };
        feedback.enabled = false;
        mcp_servers = {
          cass = {
            args = [
              "serve"
              "--stdio"
              "--mcp"
              "--data-dir"
              cassDataDir
              "--db"
              "${cassDataDir}/agent_search.db"
            ];
            command = lib.getExe cass;
            startup_timeout_sec = 8;
          };
          codeGraph = {
            args = [
              "serve"
              "--mcp"
            ];
            command = "codegraph";
            startup_timeout_sec = 8;
          };
          fff = {
            command = "fff-mcp";
            startup_timeout_sec = 8;
          };
          zvecGrep = {
            args = [
              "server"
              "--stdio"
            ];
            command = "zg";
          };
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          safari = {
            args = [ "--mcp" ];
            command = "safaridriver";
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
          "${config.home.homeDirectory}/.codex/computer-use/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient"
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
