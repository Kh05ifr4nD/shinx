_: {
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm = {
      autoNumlock = true;
      enable = true;
      enableHidpi = true;
      wayland.enable = true;
    };
    xserver.enable = true;
  };
}
