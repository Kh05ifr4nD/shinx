{ flake, ... }: { home.sessionVariables = flake.config.proxyEnv; }
