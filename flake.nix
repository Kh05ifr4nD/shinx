{
  description = "On a Snowy Day (osd) configurations for NixOS, nix-darwin and Home Manager";
  inputs = {
    coolheaded = {
      inputs = {
        flakeParts.follows = "";
        gitHooksNix.follows = "";
        treefmtNix.follows = "";
      };
      url = "github:Kh05ifr4nD/coolheaded";
    };
    darwin = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-darwin/nix-darwin/master";
    };
    den.url = "github:denful/den/v0.20.0";
    deploy-rs = {
      inputs = {
        flake-compat.follows = "";
        nixpkgs.follows = "nixpkgs";
        utils.inputs.systems.follows = "systems";
      };
      url = "github:serokell/deploy-rs/v1.0.0";
    };
    disko = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/disko";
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
    import-tree.url = "github:denful/import-tree/v0.3.0";
    llm-agents = {
      inputs = {
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
      url = "github:numtide/llm-agents.nix";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-index-database = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/nix-index-database";
    };
    nix-ld = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:Mic92/nix-ld";
    };
    nix-vscode-extensions = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/nix-vscode-extensions";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    omp = {
      inputs = {
        bun2nix-darwin-x64.follows = "";
        bun2nix.follows = "";
        crane.follows = "";
        nix-bun.follows = "";
        nixpkgs-darwin-x64.follows = "";
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "";
      };
      url = "github:can1357/oh-my-pi";
    };
    preservation.url = "github:nix-community/preservation";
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
    extra-substituters = [
      "https://cache.numtide.com?priority=45"
      "https://cache.lantian.pub/lantian?priority=50"
      "https://nix-community.cachix.org?priority=55"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    fallback = true;
  };
  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      den.systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      imports = [
        inputs.den.flakeModule
        inputs.git-hooks-nix.flakeModule
        (inputs.import-tree ./flake)
        inputs.treefmt-nix.flakeModule
      ];
    };
}
