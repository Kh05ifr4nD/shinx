{ lib, ... }:
let
  signatureAlgorithms = [
    "ssh-mldsa44-ed25519"
    "ecdsa-sha2-nistp521"
  ];
in
{
  services.openssh = {
    enable = true;
    hostKeys = [
      {
        bits = 521;
        path = "/etc/ssh/ssh_host_ecdsa521_key";
        type = "ecdsa";
      }
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
    openFirewall = lib.mkDefault true;
    settings = {
      CASignatureAlgorithms = lib.concatStringsSep "," signatureAlgorithms;
      HostKeyAlgorithms = lib.concatStringsSep "," signatureAlgorithms;
      KbdInteractiveAuthentication = false;
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "ecdh-sha2-nistp521"
      ];
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      PubkeyAcceptedAlgorithms = lib.concatStringsSep "," (
        signatureAlgorithms
        ++ [
          "ssh-mldsa44-ed25519-cert"
          "ecdsa-sha2-nistp521-cert-v01@openssh.com"
        ]
      );
      X11Forwarding = false;
    };
  };
}
