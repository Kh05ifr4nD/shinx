{ flake, pkgs, ... }: {
  imports = [ flake.inputs.omp.homeManagerModules.default ];

  programs.omp = {
    enable = true;
    package = flake.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.omp;
    settings = {
      advisor.enabled = true;
      ask.timeout = 0;
      astGrep.enabled = true;
      async.maxJobs = 12;
      bash.gitGuard = true;
      bashInterceptor.enabled = true;
      branchSummary.enabled = true;
      checkpoint.enabled = true;
      colorBlindMode = true;
      commands.enableClaudeProject = false;
      compaction = {
        methodOrder = [
          "shake"
          "remote"
          "handoff"
          "soft"
        ];
        thresholdPercent = 81;
      };
      composer.shape = "box";
      display = {
        cacheMissMarker = true;
        collapseCompacted = false;
        shimmer = "kitt";
        showTokenUsage = true;
      };
      edit.streamingAbort = true;
      extendedContext = true;
      features.unexpectedStopDetection = "smart";
      gc.compress = true;
      github.enabled = true;
      grep = {
        contextAfter = 0;
        contextBefore = 0;
      };
      modelRoles.advisor = "opencode-go/gpt-6-luna:max";
      personality = "pragmatic";
      read = {
        defaultLimit = 384;
        renderMarkdown = true;
        summarize.prose = true;
      };
      readLineNumbers = true;
      retry = {
        baseDelayMs = 1024;
        maxRetries = 6;
        usageAwareFallback = true;
        usageReservePct = 4;
      };
      secrets.enabled = true;
      setupVersion = 2;
      statusLine.separator = "slash";
      symbolPreset = "nerd";
      task = {
        agentIdleTtlMs = 1200000;
        eager = "preferred";
        isolation.enabled = true;
        maxConcurrency = 4;
        maxRecursionDepth = 1;
        showResolvedModelBadge = true;
        softRequestBudget = 0;
        structured = true;
      };
      terminal.showProgress = true;
      theme.dark = "dark-ocean";
      tools = {
        artifactHeadBytes = 16;
        artifactSpillThreshold = 48;
        artifactTailBytes = 16;
        artifactTailLines = 512;
      };
      vault.enabled = true;
      worktree = {
        onExit = "keep";
        onStart = "create";
      };
    };
  };
}
