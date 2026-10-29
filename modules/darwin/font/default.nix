{ flake, pkgs, ... }: {
  fonts.packages = with pkgs; [
    flake.inputs.coolheaded.packages.${stdenv.hostPlatform.system}.harmonyOs-sans
    lxgw-wenkai
    lxgw-wenkai-screen
    maple-mono.NF-CN-unhinted
    source-han-serif
  ];
}
