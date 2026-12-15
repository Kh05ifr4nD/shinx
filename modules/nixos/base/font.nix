{ pkgs, ... }: {
  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      defaultFonts = {
        monospace = [ "Maple Mono NF CN" ];
        serif = [ "LXGW WenKai" ];
      };
      enable = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
      };
    };

    packages = with pkgs; [
      lxgw-wenkai
      maple-mono.NF-CN-unhinted
    ];
  };
}
