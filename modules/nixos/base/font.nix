{ pkgs, ... }: {
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      lxgw-wenkai
      maple-mono.NF-CN-unhinted
    ];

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
  };
}
