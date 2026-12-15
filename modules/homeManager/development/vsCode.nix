inputs:
{ lib, pkgs, ... }:
let
  baseCommonUserSettings = {
    "[xml]" = {
      "editor.defaultFormatter" = "redhat.vscode-xml";
    };
    "dev.containers.dockerPath" = "docker";
    "diffEditor.ignoreTrimWhitespace" = false;
    "editor.foldingImportsByDefault" = true;
    "editor.fontFamily" = "\"Maple Mono NF CN\"";
    "editor.fontWeight" = "500";
    "editor.formatOnSave" = true;
    "editor.inlayHints.padding" = true;
    "editor.minimap.renderCharacters" = false;
    "editor.minimap.showSlider" = "always";
    "editor.mouseWheelZoom" = true;
    "editor.tabSize" = 2;
    "editor.wordWrap" = "bounded";
    "editor.wordWrapColumn" = 96;
    "editor.wrappingStrategy" = "advanced";
    "extensions.autoCheckUpdates" = false;
    "extensions.autoUpdate" = "off";
    "files.autoSave" = "onWindowChange";
    "git.autofetch" = true;
    "http.proxySupport" = "on";
    "nix.enableLanguageServer" = true;
    "nix.serverPath" = lib.getExe pkgs.nixd;
    "nix.serverSettings" = {
      nixd.formatting.command = [ (lib.getExe pkgs.nixfmt) ];
    };
    "nixEnvSelector.useFlakes" = true;
    "remote.SSH.remotePlatform" = {
      nsecCsv = "linux";
      nsecSev = "linux";
      nsecTdx = "linux";
      sgx = "linux";
    };
    "telemetry.feedback.enabled" = false;
    "telemetry.telemetryLevel" = "off";
    "terminal.integrated.customGlyphs" = false;
    "terminal.integrated.suggest.enabled" = true;
    "update.mode" = "none";
    "update.showReleaseNotes" = false;
    "window.zoomLevel" = 1.25;
    "workbench.colorTheme" = "SynthWave '84";
    "workbench.enableExperiments" = false;
    "workbench.iconTheme" = "material-icon-theme";
    "xml.codeLens.enabled" = true;
    "xml.format.maxLineWidth" = 0;
  };

  commonExtensions = supportedExtensions (
    with marketplace;
    [
      aaron-bond.better-comments
      adpyke.codesnap
      arrterian.nix-env-selector
      cuelangorg.vscode-cue
      dotjoshjohnson.xml
      evgeniypeshkov.syntax-highlighter
      fill-labs.dependi
      github.vscode-github-actions
      janisdd.vscode-edit-csv
      jnoortheen.nix-ide
      kisstkondoros.vscode-gutter-preview
      marketplaceUniversal.katsute.code-background
      mechatroner.rainbow-csv
      mhutchie.git-graph
      mkhl.direnv
      ms-vscode-remote.remote-containers
      ms-vscode-remote.remote-ssh
      ms-vscode-remote.remote-ssh-edit
      ms-vscode.remote-explorer
      myriad-dreamin.tinymist
      pkief.material-icon-theme
      redhat.vscode-xml
      redhat.vscode-yaml
      robbowen.synthwave-vscode
      streetsidesoftware.code-spell-checker
      tamasfe.even-better-toml
      thenuprojectcontributors.vscode-nushell-lang
      tomoki1207.pdf
      usernamehw.errorlens
      yzhang.markdown-all-in-one
      zh9528.file-size
    ]
  );

  commonUserSettings = baseCommonUserSettings // {
    "chat.disableAIFeatures" = true;
    "settingsSync.ignoredExtensions" = [
      "github.copilot"
      "github.copilot-chat"
    ];
    "settingsSync.ignoredSettings" = managedSettingKeys;
  };

  cppExtensions = with marketplace; [
    jeff-hykin.better-cpp-syntax
    llvm-vs-code-extensions.vscode-clangd
  ];

  managedSettingKeys = lib.sort (a: b: a < b) (
    lib.unique (
      builtins.attrNames baseCommonUserSettings
      ++ builtins.attrNames rustUserSettings
      ++ builtins.attrNames texUserSettings
      ++ [
        "chat.disableAIFeatures"
        "settingsSync.ignoredExtensions"
        "settingsSync.ignoredSettings"
      ]
    )
  );

  marketplace =
    (pkgsWithVsCodeExtensions.nix-vscode-extensions.forVSCodeVersion pkgs.vscode.version)
    .vscode-marketplace-release;
  marketplaceUniversal =
    inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.vscode-marketplace-universal;
  pkgsWithVsCodeExtensions = pkgs.extend inputs.nix-vscode-extensions.overlays.default;

  rustExtensions = with marketplace; [
    rust-lang.rust-analyzer
    sunshaoce.risc-v
  ];

  rustUserSettings = {
    "rust-analyzer.check.command" = "clippy";
    "rust-analyzer.diagnostics.styleLints.enable" = true;
    "rust-analyzer.imports.preferNoStd" = true;
    "rust-analyzer.inlayHints.closureCaptureHints.enable" = true;
    "rust-analyzer.inlayHints.closureReturnTypeHints.enable" = "always";
    "rust-analyzer.inlayHints.discriminantHints.enable" = "always";
    "rust-analyzer.inlayHints.expressionAdjustmentHints.enable" = "always";
    "rust-analyzer.inlayHints.genericParameterHints.lifetime.enable" = true;
    "rust-analyzer.inlayHints.genericParameterHints.type.enable" = true;
    "rust-analyzer.inlayHints.implicitDrops.enable" = true;
    "rust-analyzer.inlayHints.implicitSizedBoundHints.enable" = true;
    "rust-analyzer.inlayHints.lifetimeElisionHints.enable" = "skip_trivial";
    "rust-analyzer.inlayHints.rangeExclusiveHints.enable" = true;
    "rust-analyzer.inlayHints.reborrowHints.enable" = "always";
    "rust-analyzer.lens.references.adt.enable" = true;
    "rust-analyzer.lens.references.enumVariant.enable" = true;
    "rust-analyzer.lens.references.method.enable" = true;
    "rust-analyzer.lens.references.trait.enable" = true;
    "rust-analyzer.semanticHighlighting.operator.specialization.enable" = true;
    "rust-analyzer.semanticHighlighting.punctuation.enable" = true;
    "rust-analyzer.semanticHighlighting.punctuation.separate.macro.bang" = true;
    "rust-analyzer.semanticHighlighting.punctuation.specialization.enable" = true;
    "rust-analyzer.showSyntaxTree" = true;
    "rust-analyzer.workspace.symbol.search.kind" = "all_symbols";
  };

  supportedExtensions = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform);
  texExtensions = with marketplace; [
    james-yu.latex-workshop
    ltex-plus.vscode-ltex-plus
  ];

  texUserSettings = {
    "latex-workshop.formatting.latex" = "tex-fmt";
    "latex-workshop.formatting.tex-fmt.path" = lib.getExe pkgs.tex-fmt;
    "latex-workshop.view.pdf.viewer" = "tab";
    "ltex.ltex-ls.path" = "${pkgs.ltex-ls-plus}";
    "workbench.editorAssociations" = {
      "*.pdf" = "latex-workshop-pdf-hook";
      "*.PDF" = "latex-workshop-pdf-hook";
    };
  };
in
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  home.file.".vscode/argv.json".text =
    builtins.toJSON {
      "enable-crash-reporter" = false;
      locale = "en";
    }
    + "\n";

  programs.vscode = {
    enable = true;
    mutableExtensionsDir = false;
    package = null;

    profiles = {
      "C++" = {
        extensions = commonExtensions ++ supportedExtensions cppExtensions;
        userSettings = commonUserSettings;
      };

      default = {
        extensions = commonExtensions;
        userSettings = commonUserSettings;
      };

      Rust = {
        extensions = commonExtensions ++ supportedExtensions rustExtensions;
        userSettings = commonUserSettings // rustUserSettings;
      };

      TeX = {
        extensions =
          lib.remove marketplace.tomoki1207.pdf commonExtensions ++ supportedExtensions texExtensions;
        userSettings = commonUserSettings // texUserSettings;
      };
    };
  };
}
