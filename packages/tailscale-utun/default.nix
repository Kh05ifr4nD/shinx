{ lib, tailscale }:

tailscale.overrideAttrs (old: {
  meta = old.meta // {
    platforms = lib.platforms.darwin;
  };

  postConfigure = (old.postConfigure or "") + ''
    tunDir=vendor/github.com/tailscale/wireguard-go/tun
    chmod u+w "$tunDir" "$tunDir/tun_darwin.go"
    patch -d "$tunDir" -p1 < ${./utun-receiveBuffer.patch}
  '';
})
