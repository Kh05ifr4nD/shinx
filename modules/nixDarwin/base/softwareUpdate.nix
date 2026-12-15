{
  system.defaults = {
    CustomSystemPreferences = {
      "/Library/Preferences/com.apple.commerce".AutoUpdate = false;
      "/Library/Preferences/com.apple.SoftwareUpdate" = {
        # macOS 27 can still report automatic checks enabled via softwareupdate --schedule.
        AutomaticCheckEnabled = false;
        AutomaticDownload = false;
        ConfigDataInstall = true;
        CriticalUpdateInstall = true;
      };
    };
    SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;
  };
}
