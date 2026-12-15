user:
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  gitGpg =
    if pkgs.stdenv.hostPlatform.isDarwin then
      toString (
        pkgs.writeShellScript "git-gpg" ''
          if [ "''${1:-}" = --status-fd=2 ] && [ "''${2:-}" = -bsau ] \
            && passphrase=$(/usr/bin/security find-generic-password -s osd.openpgp -a "''${3:-}" -w 2>/dev/null); then
            exec ${gpg} --pinentry-mode loopback --passphrase-fd 3 "$@" 3<<< "$passphrase"
          fi
          exec ${gpg} "$@"
        ''
      )
    else
      gpg;
  gitSendEmailCredentialHelper =
    if sendEmailPassPath != null then
      toString (
        pkgs.writeShellScript "git-credential-sendemail" ''
          [ "''${1:-}" = get ] || exit 0
          pass=""
          IFS= read -r pass < ${lib.escapeShellArg sendEmailPassPath} || [ -n "$pass" ] || exit 1
          printf 'password=%s\n' "$pass"
        ''
      )
    else
      null;
  gpg = "${pkgs.gnupg}/bin/gpg";
  sendEmailPassPath = osConfig.sops.secrets."git-send-email/smtpPass".path or null;
  signingConfig = osConfig.sops.secrets."git-signing/key.conf".path or null;
in
{
  programs = {
    git = {
      enable = true;
      ignores = [
        "*.log"
        "*.swo"
        "*.swp"
        ".#"
        ".devenv/"
        ".direnv/"
        ".DS_Store"
        "result"
        "result-*"
        "~"
      ];
      lfs = {
        enable = true;
      };
      settings = {
        core.autocrlf = "input";
        gpg.program = gitGpg;
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        user = {
          inherit (user) email;
          name = user.gitName;
        };
      }
      // lib.optionalAttrs (signingConfig != null) {
        commit.gpgsign = true;
        include.path = signingConfig;
        tag.gpgsign = true;
      }
      // lib.optionalAttrs (gitSendEmailCredentialHelper != null) {
        credential."smtp://smtp.gmail.com:587".helper = [
          ""
          gitSendEmailCredentialHelper
        ];
        sendemail = {
          chainReplyTo = false;
          confirm = "auto";
          from = "${user.gitName} <${user.email}>";
          smtpEncryption = "tls";
          smtpServer = "smtp.gmail.com";
          smtpServerPort = 587;
          smtpUser = user.email;
          suppresscc = "self";
        };
      };
    };
  };
}
