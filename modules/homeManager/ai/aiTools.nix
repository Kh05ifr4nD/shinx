{
  inputs,
  loginEnvironmentAgent,
  settings,
}:
{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  agentNames = [
    "codegraph"
    "deja-vu"
    "rtk"
    "skills"
  ];
  codexHome = "${config.home.homeDirectory}/.codex";
  codexModule = "${modulesPath}/programs/codex";
  inherit (inputs) coolheaded;
  coolheadedPackages = coolheaded.packages.${system};
  deja = lib.getExe' (pick "deja-vu") "deja";
  dejaAgent = {
    EnvironmentVariables.PATH = "${config.home.profileDirectory}/bin:/usr/bin:/bin";
    WorkingDirectory = config.home.homeDirectory;
  };
  dejaSocket = "${config.home.homeDirectory}/.cache/deja/mcp.sock";
  hasSafariMcp = coolheadedPackages ? safariMcp;
  llmAgents = inputs.llm-agents.packages.${system};
  pick = name: llmAgents.${name} or pkgs.${name};
  system = pkgs.stdenv.hostPlatform.system;
  telemetryOptOutEnv = {
    BROWSER_USE_DISABLE_AMBIENT_NETWORK = "1";
    DO_NOT_TRACK = "1";
    NODE_REPL_DISABLE_ANALYTICS = "1";
    OMO_CODEX_DISABLE_POSTHOG = "1";
    OMO_DISABLE_POSTHOG = "1";
    OMO_SEND_ANONYMOUS_TELEMETRY = "0";
    SPARKLE_UPDATE_INTERVAL_MINUTES = "0";
  };
  tomlFormat = pkgs.formats.toml { };
  inherit (coolheadedPackages) zvecGrep;
in
{
  disabledModules = [ codexModule ];
  home = {
    file.".zvec-grep/config.json".text = builtins.toJSON {
      defaults.embedding = "local/qwen3-embedding-0.6b";
      version = 1;
    };

    packages =
      map pick agentNames
      ++ [
        pkgs.zstd
        zvecGrep
      ]
      ++ lib.optionals hasSafariMcp [ coolheadedPackages.safariMcp ];

    sessionVariables = telemetryOptOutEnv // {
      CODEX_HOME = codexHome;
    };
  };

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
        config = config // {
          home = config.home // {
            preferXdgDirectories = false;
          };
        };
        inherit lib pkgs;
      }
    )
  ];

  launchd.agents = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    codex-telemetry-opt-out = loginEnvironmentAgent telemetryOptOutEnv;
    deja-embed = {
      config = dejaAgent // {
        LowPriorityIO = true;
        ProcessType = "Background";
        # embed refreshes the text index before computing missing vectors.
        ProgramArguments = [
          deja
          "embed"
        ];
        StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/deja-embed.log";
        # Every three hours, including a catch-up after sleep.
        StartCalendarInterval = lib.genList (i: {
          Hour = i * 3;
          Minute = 17;
        }) 8;
      };
      enable = true;
    };
    deja-mcp = {
      config = lib.recursiveUpdate dejaAgent {
        # Replacing transcript records between embedding runs invalidates vector offsets.
        EnvironmentVariables.DEJA_NO_AUTO_INDEX = "1";
        KeepAlive = true;
        ProgramArguments = [
          deja
          "mcp"
          "--unix-socket"
          dejaSocket
        ];
        ThrottleInterval = 10;
      };
      enable = true;
    };
  };

  programs = {
    codex = {
      enable = true;
      mutableSettings = true;
      package = llmAgents.codex or pkgs.codex;
      settings = {
        analytics.enabled = false;
        approval_policy = "never";
        approvals_reviewer = "auto_review";
        # GitHub Connector: opt in to reads only. Use gh for writes.
        apps.connector_76869538009648d5b282a4bb21c3d157 = {
          default_tools_enabled = false;
          enabled = true;
          tools =
            lib.genAttrs
              [
                "github.compare_commits"
                "github.download_user_content"
                "github.download_workflow_artifact"
                "github.fetch"
                "github.fetch_blob"
                "github.fetch_commit"
                "github.fetch_commit_workflow_runs"
                "github.fetch_file"
                "github.fetch_issue"
                "github.fetch_issue_comments"
                "github.fetch_pr"
                "github.fetch_pr_comments"
                "github.fetch_pr_file_patch"
                "github.fetch_pr_patch"
                "github.fetch_workflow_job_logs"
                "github.fetch_workflow_job_steps"
                "github.fetch_workflow_run_artifacts"
                "github.fetch_workflow_run_jobs"
                "github.get_commit_combined_status"
                "github.get_issue_comment_reactions"
                "github.get_pr_diff"
                "github.get_pr_info"
                "github.get_pr_mergeability"
                "github.get_pr_reactions"
                "github.get_pr_review_comment_reactions"
                "github.get_pr_statuses"
                "github.get_profile"
                "github.get_repo"
                "github.get_repo_collaborator_permission"
                "github.get_user_login"
                "github.get_users_recent_prs_in_repo"
                "github.list_installations"
                "github.list_installed_accounts"
                "github.list_pr_changed_filenames"
                "github.list_pull_request_review_threads"
                "github.list_pull_request_reviews"
                "github.list_recent_issues"
                "github.list_repositories"
                "github.list_repositories_by_affiliation"
                "github.list_repositories_by_installation"
                "github.list_user_org_memberships"
                "github.list_user_orgs"
                "github.search"
                "github.search_branches"
                "github.search_commits"
                "github.search_installed_repositories_streaming"
                "github.search_installed_repositories_v2"
                "github.search_issues"
                "github.search_prs"
                "github.search_repositories"
              ]
              (_: {
                enabled = true;
              });
        };
        check_for_update_on_startup = false;
        features = {
          apply_patch_streaming_events = true;
          chronicle = false;
          current_time_reminder = true;
          in_app_updates = false;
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
            args = [
              "mcp"
            ]
            ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
              "--connect"
              dejaSocket
            ];
            command = "deja";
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
        model = "gpt-6.3-astra";
        model_auto_compact_token_limit = 425984;
        model_context_window = 458752;
        model_reasoning_effort = "medium";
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
    };

    lazyCodexAi = {
      context7 = false;
      enable = true;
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

  xdg.configFile."deja/config.toml".source = tomlFormat.generate "deja-config.toml" {
    embed = {
      batch = 8;
      model = "nemotron-3-embed-8b";
      passage_prefix = "passage: ";
      query_prefix = "query: ";
      url = "http://[${settings.tailnetIPv6.nsecSev}]:18080/v1/embeddings";
    };
  };
}
