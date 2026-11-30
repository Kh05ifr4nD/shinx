{ lib, ... }:
let
  proxy = "http://127.0.0.1:20122";
  proxyEnv = {
    all_proxy = proxy;
    http_proxy = proxy;
    https_proxy = proxy;
    no_proxy = "localhost,127.0.0.1,::1,.local,100.64.0.0/10";
  };
in
{
  proxyEnv =
    proxyEnv // lib.mapAttrs' (name: value: lib.nameValuePair (lib.toUpper name) value) proxyEnv;

  user = {
    email = "meandSSH0219@gmail.com";
    full-name = "Sorasaki Hina";
    git-name = "Kh05ifr4nD";
    name = "meandssh";
  };
}
