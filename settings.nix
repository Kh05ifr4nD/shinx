{ lib }:
let
  proxy = "http://127.0.0.1:20122";
  proxyEnv = {
    all_proxy = proxy;
    http_proxy = proxy;
    https_proxy = proxy;
    no_proxy = lib.concatStringsSep "," (
      [
        ".local"
        "100.64.0.0/10"
        "127.0.0.1"
        "::1"
        "localhost"
      ]
      ++ builtins.attrValues tailnetIPv6
    );
  };
  tailnetIPv6 = {
    appleA3448 = "fd7a:115c:a1e0::3a32:1b81";
    nsecSev = "fd7a:115c:a1e0::2932:c525";
  };
in
{
  proxyEnv =
    proxyEnv // lib.mapAttrs' (name: value: lib.nameValuePair (lib.toUpper name) value) proxyEnv;

  inherit tailnetIPv6;

  user = {
    email = "Kh05ifr4nD98@gmail.com";
    gitName = "Yuhan Ren";
    name = "meandssh";
  };
}
