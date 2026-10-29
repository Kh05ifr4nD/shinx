{
  description = "NixOS & Nix Darwin & Home Manager 统一配置";
  inputs = {
    coolheaded = {
      inputs = {
        flakeParts.follows = "";
        gitHooksNix.follows = "";
        nixpkgs.follows = "nixpkgs";
        pyprojectBuildSystems.follows = "";
        pyprojectNix.follows = "";
        treefmtNix.follows = "";
        uv2nix.follows = "";
      };
      url = "github:Kh05ifr4nD/coolheaded";
    };
    disko = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/disko/latest";
    };
    flake-parts = {
      inputs.nixpkgs-lib.follows = "nixpkgs";
      url = "github:hercules-ci/flake-parts";
    };
    git-hooks-nix = {
      inputs = {
        flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
      };
      url = "github:cachix/git-hooks.nix";
    };
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager";
    };
    homebrew-brewforge-chinese = {
      flake = false;
      url = "github:Brewforge/homebrew-chinese";
    };
    homebrew-cask = {
      flake = false;
      url = "github:homebrew/homebrew-cask";
    };
    homebrew-core = {
      flake = false;
      url = "github:homebrew/homebrew-core";
    };
    homebrew-stablyai-orca = {
      flake = false;
      url = "github:stablyai/homebrew-orca";
    };
    llm-agents = {
      inputs = {
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
        treefmt-nix.follows = "treefmt-nix";
      };
      url = "github:numtide/llm-agents.nix";
    };
    musnix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:musnix/musnix";
    };
    nix-darwin = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-darwin/nix-darwin/master";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-ld = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:Mic92/nix-ld";
    };
    nix-vscode-extensions = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/nix-vscode-extensions";
    };
    nixos-unified.url = "github:srid/nixos-unified";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    omp = {
      inputs = {
        bun2nix.follows = "";
        bun2nix-darwin-x64.follows = "";
        crane.follows = "";
        nix-bun.follows = "";
        nixpkgs.follows = "nixpkgs";
        nixpkgs-darwin-x64.follows = "";
        rust-overlay.follows = "";
      };
      url = "github:can1357/oh-my-pi";
    };
    sops-nix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:Mic92/sops-nix";
    };
    systems.url = "github:nix-systems/default";
    treefmt-nix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:numtide/treefmt-nix";
    };
  };
  nixConfig = {
    http2 = false;
    connect-timeout = 8;
    download-attempts = 4;
    extra-substituters = [
      "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store"
      "https://mirror.nju.edu.cn/nix-channels/store"
      "https://cache.numtide.com"
      "https://cache.thalheim.io"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.thalheim.io-1:R7msbosLEZKrxk/lKxf9BTjOOH7Ax3H0Qj0/6wiHOgc="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    fallback = true;
    narinfo-cache-negative-ttl = 60;
    stalled-download-timeout = 16;
  };
  outputs =
    { nixos-unified, ... }@inputs:
    nixos-unified.lib.mkFlake {
      inherit inputs;
      root = ./.;
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    };
}
