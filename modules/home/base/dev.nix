{ pkgs, ... }: {
  home.packages = with pkgs; [
    beets
    cue
    just
    just-lsp
    nixd
    nixfmt
    yq-go
  ];
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
