{ pkgs, ... }: {
  home.packages = with pkgs; [
    fastfetch
    file
    gh
    hyperfine
    yubikey-manager
  ];
  programs = {
    btop = {
      enable = true;
    };
    fastfetch = {
      enable = true;
    };
    fd = {
      enable = true;
    };
    fzf = {
      enable = true;
      historyWidget.nushell.command = "";
    };
    ripgrep = {
      enable = true;
    };
    yazi = with builtins; {
      enable = true;
      enableNushellIntegration = true;
      flavors.catppuccin-mocha = ./yazi/catppuccin-mocha.yazi;
      settings = fromTOML (readFile ./yazi/yazi.toml);
      shellWrapperName = "y";
      theme = fromTOML (readFile ./yazi/theme.toml);
    };
    zoxide = {
      enable = true;
      enableNushellIntegration = true;
    };
  };
}
