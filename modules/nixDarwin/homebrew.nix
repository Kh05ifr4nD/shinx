{ inputs, settings }:
{ config, pkgs, ... }:
let
  inherit (inputs) homebrew-brewforge-chinese homebrew-cask homebrew-core;
  homebrewCurlConfig = pkgs.writeText "homebrew-curlrc" ''
    connect-timeout = 12
    retry-all-errors
    retry-connrefused
    retry-delay = 4
  '';
  homebrewNetworkEnv = {
    HOMEBREW_CURL_RETRIES = "4";
    HOMEBREW_CURLRC = "${homebrewCurlConfig}";
    HOMEBREW_DOWNLOAD_CONCURRENCY = "4";
  };
  inherit (settings) user;
in
{
  homebrew = {
    caskArgs.input_methoddir = "/Users/${user.name}/Library/Input Methods";
    casks = [
      "antigravity"
      "brewforge/chinese/gui-for-singbox"
      "chatgpt"
      "cuadriver"
      "ghostty"
      "hammerspoon"
      "mos"
      "obsidian"
      "orbstack"
      "paseo"
      "qq"
      "steam"
      "tencent-meeting"
      "visual-studio-code"
      "vlc"
      "wetype"
      "yubico-authenticator"
      "zotero"
    ];
    enable = true;
    global.autoUpdate = false;
    greedyCasks = true;
    masApps = {
      "Imp Translate" = 6764317525;
      "Microsoft Excel" = 462058435;
      "Microsoft PowerPoint" = 462062816;
      "Microsoft Word" = 462054704;
      "OneDrive" = 823766827;
      "WeChat" = 836500024;
      "Windows App" = 1295203466;
      "Xcode" = 497799835;
    };
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
      extraEnv = settings.proxyEnv // homebrewNetworkEnv;
      upgrade = true;
    };
    taps = builtins.attrNames config.nix-homebrew.taps;
  };

  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    autoMigrate = false;
    enable = true;
    mutableTaps = false;
    taps = {
      "brewforge/homebrew-chinese" = homebrew-brewforge-chinese;
      "homebrew/homebrew-cask" = homebrew-cask;
      "homebrew/homebrew-core" = homebrew-core;
    };
    user = user.name;
  };
}
