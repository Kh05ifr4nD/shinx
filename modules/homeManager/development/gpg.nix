{
  config,
  lib,
  pkgs,
  ...
}:
let
  # 30 days. default is idle timeout; max is hard cap from first unlock.
  cacheTtl = 2592000;
  gpgAgentConfig = ''
    default-cache-ttl ${toString cacheTtl}
    default-cache-ttl-ssh ${toString cacheTtl}
    enable-ssh-support
    grab
    max-cache-ttl ${toString cacheTtl}
    max-cache-ttl-ssh ${toString cacheTtl}
    pinentry-program ${pkgs.pinentry_mac}/bin/pinentry-mac
  '';
in
{
  home.file.".gnupg/gpg-agent.conf" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = gpgAgentConfig;
  };

  programs.gpg = {
    enable = true;
    settings = {
      auto-key-retrieve = true;
      default-new-key-algo = "nistp521/cert,sign+nistp521/encr";
      keyid-format = "0xlong";
      keyserver = "hkps://keys.openpgp.org";
      list-options = "show-uid-validity";
      personal-cipher-preferences = "AES256 AES192 AES";
      personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
      personal-digest-preferences = "SHA512 SHA384 SHA256";
      verify-options = "show-uid-validity";
      with-fingerprint = true;
    };
  };

  programs.nushell.extraConfig = lib.mkIf config.programs.nushell.enable ''
    let gpgTty = (^tty | complete)
    if $gpgTty.exit_code == 0 {
      $env.GPG_TTY = ($gpgTty.stdout | str trim)
      ${pkgs.gnupg}/bin/gpg-connect-agent --quiet updatestartuptty /bye | ignore
    }
    ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      $env.SSH_AUTH_SOCK = (${pkgs.gnupg}/bin/gpgconf --list-dirs agent-ssh-socket | str trim)
    ''}
  '';

  services.gpg-agent = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    defaultCacheTtl = cacheTtl;
    defaultCacheTtlSsh = cacheTtl;
    enable = true;
    enableNushellIntegration = false;
    enableSshSupport = true;
    maxCacheTtl = cacheTtl;
    maxCacheTtlSsh = cacheTtl;
    pinentry.package = lib.mkDefault pkgs.pinentry-curses;
  };

  xdg.configFile."sops/gnupg/gpg-agent.conf" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = "pinentry-program ${pkgs.pinentry_mac}/bin/pinentry-mac\n";
  };
}
