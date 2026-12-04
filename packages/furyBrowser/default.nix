{
  fetchurl,
  lib,
  makeWrapper,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "furyBrowser";
  version = "0.8.0";

  src = fetchurl {
    url = "https://github.com/furyteamtop/fury-antidetect-browser/releases/download/v${finalAttrs.version}/fury-${finalAttrs.version}-macos-arm64.app.tar.gz";
    hash = "sha256-3blwIgUMLLXgVrMnWOZkVLhq+BD8/2iXkA8qt06ZLc8=";
  };

  sourceRoot = ".";
  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  # Preserve the upstream Developer ID signature and stapled notarization ticket.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    cp -a Fury.app "$out/Applications/"

    makeWrapper /usr/bin/open "$out/bin/furyBrowser" \
      --add-flag -a \
      --add-flag "$out/Applications/Fury.app" \
      --add-flag --args

    runHook postInstall
  '';

  meta = {
    description = "Free, open-source anti-detect browser";
    homepage = "https://furybrowser.dev";
    changelog = "https://github.com/furyteamtop/fury-antidetect-browser/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    mainProgram = "furyBrowser";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
