{ flake, ... }: { nix.envVars = flake.config.proxyEnv; }
