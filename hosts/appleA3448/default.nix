args@{ inputs, settings }:
let
  sshUser = settings.user.name;
in
{
  darwin = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.coolheaded.packages.${pkgs.stdenv.hostPlatform.system}.furyBrowser
    ];
    imports = [ (import ./tailscale.nix args) ];

    services.openssh = {
      enable = true;
      extraConfig = ''
        AllowUsers ${sshUser}@fd7a:115c:a1e0::9232:2570
        HostKeyAlgorithms ecdsa-sha2-nistp521
        PubkeyAcceptedAlgorithms ecdsa-sha2-nistp521
        AuthenticationMethods publickey
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        AuthorizedKeysFile none
      '';
      hostKeys = [
        {
          bits = 521;
          path = "/etc/ssh/ssh_host_ecdsa521_key";
          type = "ecdsa";
        }
      ];
    };

    sops.defaultSopsFile = ../../secrets/appleA3448.yaml;

    users.users.${sshUser}.openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp521 AAAAE2VjZHNhLXNoYTItbmlzdHA1MjEAAAAIbmlzdHA1MjEAAACFBAAnFQhZqoDPvf235A4h+7nmvN5kC5JtN/+1ZhY1lx7kXefm7hEHgDmobljelE8OyIoOvFQPcCt0nSIJq0XYnrRpZAG2f389FxdBqVpqKkc7M6wgy60eW2qnnDCjpp4GW2UXwisWD0OAUMNCfquFSp6OzlKIzw/BgxH2vPtXaCz7z7G+2w== nsecTdx"
    ];
  };

  homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.file.".hammerspoon/init.lua".text = builtins.readFile ./hammerspoon.lua;

      home.packages = [ agents.antigravity-cli ];
      imports = [ inputs.coolheaded.homeModules.paseo ];

      # Antigravity reads its OAuth session from the macOS login Keychain.
      launchd.agents.paseo = {
        domain = "gui";
        # The CLI connects to the first listener. This Mac cannot reach its own utun IPv6.
        config.EnvironmentVariables.PASEO_LISTEN =
          let
            port = toString config.services.paseo.port;
          in
          lib.mkForce "127.0.0.1:${port},[${settings.tailnetIPv6.appleA3448}]:${port}";
      };
      services.paseo = {
        enable = true;
        package = agents.paseo;
        port = 6767;
        relay.enable = false;
      };
    };
}
