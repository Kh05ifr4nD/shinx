{ flake, ... }:
let
  inherit (flake.config) user;
in
{
  system.defaults = {
    CustomUserPreferences = {
      "com.apple.AppleMultitouchTrackpad" = {
        TrackpadHorizScroll = true;
        TrackpadScroll = true;
      };
      "com.apple.driver.AppleBluetoothMultitouch.trackpad" = {
        TrackpadHorizScroll = true;
        TrackpadScroll = true;
      };
      "com.apple.HIToolbox" = {
        AppleDictationAutoEnable = false;
        AppleEnabledInputSources = [
          {
            InputSourceKind = "Keyboard Layout";
            "KeyboardLayout ID" = 252;
            "KeyboardLayout Name" = "ABC";
          }
        ];
        AppleInputSourceHistory = [
          {
            InputSourceKind = "Keyboard Layout";
            "KeyboardLayout ID" = 252;
            "KeyboardLayout Name" = "ABC";
          }
        ];
        AppleSelectedInputSources = [
          {
            InputSourceKind = "Keyboard Layout";
            "KeyboardLayout ID" = 252;
            "KeyboardLayout Name" = "ABC";
          }
        ];
      };
      "com.caldis.Mos" = {
        deadZone = 1.0;
        duration = 4.35;
        optionsExist = "optionsExist";
        reverse = false;
        reverseHorizontal = false;
        reverseVertical = true;
        smooth = true;
        smoothHorizontal = true;
        smoothSimTrackpad = false;
        smoothVertical = true;
        speed = 2.0;
        step = 30.0;
      };
      "io.tailscale.ipn.macos" = {
        HideDockIcon = true;
        TailscaleStartOnLogin = true;
        UseTailscaleDNSSettings = "never";
      };
      NSGlobalDomain = {
        AppleActionOnDoubleClick = "Fill";
        AppleAccentColor = 5;
        AppleReduceDesktopTinting = false;
      };
    };

    NSGlobalDomain = {
      "com.apple.mouse.tapBehavior" = 1;
      "com.apple.swipescrolldirection" = true;
      "com.apple.trackpad.enableSecondaryClick" = true;
      "com.apple.trackpad.forceClick" = true;
      "com.apple.trackpad.scaling" = 2.5;
      AppleEnableMouseSwipeNavigateWithScrolls = true;
      AppleEnableSwipeNavigateWithScrolls = true;
      AppleInterfaceStyle = "Dark";
      AppleInterfaceStyleSwitchesAutomatically = false;
      ApplePressAndHoldEnabled = false;
      AppleScrollerPagingBehavior = true;
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      AppleShowScrollBars = "Automatic";
      InitialKeyRepeat = 30;
      KeyRepeat = 2;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSDocumentSaveNewDocumentsToCloud = false;
      NSScrollAnimationEnabled = true;
      NSTableViewDefaultSizeMode = 2;
    };

    WindowManager.EnableTiledWindowMargins = false;

    dock = {
      appswitcher-all-displays = true;
      autohide = true;
      autohide-delay = 0.12;
      autohide-time-modifier = 0.8;
      enable-spring-load-actions-on-all-items = true;
      expose-animation-duration = 0.5;
      expose-group-apps = true;
      largesize = 72;
      launchanim = true;
      magnification = true;
      mineffect = "genie";
      minimize-to-application = false;
      mouse-over-hilite-stack = true;
      mru-spaces = false;
      orientation = "bottom";
      persistent-apps = [
        { app = "/System/Applications/Apps.app"; }
        { app = "/System/Applications/Utilities/Activity Monitor.app"; }
        { app = "/System/Applications/System Settings.app"; }
        { app = "/Applications/Safari.app"; }
        { app = "/Applications/Ghostty.app"; }
        { app = "/Applications/Visual Studio Code.app"; }
        { app = "/Applications/ChatGPT.app"; }
        { app = "/Applications/Antigravity.app"; }
        { app = "/Applications/Zotero.app"; }
      ];
      persistent-others = [
        {
          folder = {
            arrangement = "date-added";
            displayas = "folder";
            path = "/Users/${user.name}/Downloads";
            showas = "grid";
          };
        }
      ];
      scroll-to-open = true;
      showAppExposeGestureEnabled = true;
      showDesktopGestureEnabled = true;
      showMissionControlGestureEnabled = true;
      show-process-indicators = true;
      show-recents = true;
      showhidden = true;
      slow-motion-allowed = false;
      static-only = false;
      tilesize = 56;
      wvous-bl-corner = 2;
      wvous-br-corner = 4;
      wvous-tl-corner = 1;
      wvous-tr-corner = 1;
    };

    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      QuitMenuItem = true;
      ShowPathbar = true;
      ShowStatusBar = true;
    };

    hitoolbox.AppleFnUsageType = "Show Emoji & Symbols";

    trackpad = {
      ActuationStrength = 0;
      Clicking = true;
      DragLock = false;
      Dragging = true;
      FirstClickThreshold = 1;
      ForceSuppressed = false;
      SecondClickThreshold = 2;
      TrackpadCornerSecondaryClick = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerPinchGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
      TrackpadMomentumScroll = true;
      TrackpadPinch = true;
      TrackpadRightClick = true;
      TrackpadRotate = true;
      TrackpadThreeFingerDrag = true;
      TrackpadThreeFingerHorizSwipeGesture = 0;
      TrackpadThreeFingerTapGesture = 0;
      TrackpadThreeFingerVertSwipeGesture = 0;
      TrackpadTwoFingerDoubleTapGesture = true;
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
    };
  };
}
