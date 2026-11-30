{
  config,
  flake,
  lib,
  pkgs,
  ...
}:
let
  inherit (flake.config) user;
  keyboardBacklight = {
    autoBrightness = true;
    brightness = null;
    idleDimTime = 300;
    idleDimming = true;
  };
  macBrightnessctl = pkgs.callPackage (flake.inputs.self + /packages/mac-brightnessctl) { };
  nuLoginShell = "/run/current-system/sw/bin/nu";
  home = config.home-manager.users.${user.name};
  nushell = home.programs.nushell.package;
  guiPath = lib.concatStringsSep ":" (
    lib.unique (
      home.home.sessionPath
      ++ lib.splitString ":" (
        lib.replaceStrings [ "$HOME" "$USER" ] [ home.home.homeDirectory user.name ]
          config.environment.systemPath
      )
    )
  );
  runAsUser = command: ''
    launchctl asuser "$(id -u -- ${lib.escapeShellArg user.name})" sudo --user=${lib.escapeShellArg user.name} -- ${command}
  '';
  runAsUserShell = script: runAsUser "/bin/sh -c ${lib.escapeShellArg script}";
  toCliBool = value: if value then "1" else "0";
in
{
  environment = {
    shells = [ nushell ];
  };

  programs.zsh.enable = true;

  system.activationScripts.preActivation.text = ''
    echo >&2 "configuring persistent GUI executable search path..."
    /bin/launchctl config user path ${lib.escapeShellArg guiPath}
    ${runAsUser "/bin/launchctl setenv PATH ${lib.escapeShellArg guiPath}"}
  '';

  system.activationScripts.postActivation.text = lib.mkBefore ''
    echo >&2 "setting keyboard backlight..."
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -a ${toCliBool keyboardBacklight.autoBrightness}"}
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -s ${
      toCliBool (!keyboardBacklight.idleDimming)
    }"}
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -t ${toString keyboardBacklight.idleDimTime}"}
    ${lib.optionalString (keyboardBacklight.brightness != null) (
      runAsUser "${macBrightnessctl}/bin/mac-brightnessctl ${toString keyboardBacklight.brightness}"
    )}

    echo >&2 "setting login shell..."
    if [ "$(dscl . -read ${lib.escapeShellArg "/Users/${user.name}"} UserShell 2>/dev/null | awk '{ print $2 }')" != ${lib.escapeShellArg nuLoginShell} ]; then
      dscl . -create ${lib.escapeShellArg "/Users/${user.name}"} UserShell ${lib.escapeShellArg nuLoginShell}
    fi

    echo >&2 "removing unused Apple input method preferences..."
    ${runAsUserShell ''
      /usr/bin/defaults delete com.apple.inputmethod.CoreChineseEngineFramework 2>/dev/null || true
      /usr/bin/defaults delete com.apple.speech.recognition.AppleSpeechRecognition.prefs 2>/dev/null || true
      /usr/bin/killall TextInputMenuAgent TextInputSwitcher cfprefsd SystemUIServer 2>/dev/null || true
    ''}

  '';

  users.users.${user.name}.shell = nushell;
}
