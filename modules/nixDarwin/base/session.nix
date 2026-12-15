{ macBrightnessctl, user }:
{ config, lib, ... }:
let
  guiPath = lib.concatStringsSep ":" (
    lib.unique (
      home.home.sessionPath
      ++ lib.splitString ":" (
        lib.replaceStrings [ "$HOME" "$USER" ] [ home.home.homeDirectory user.name ]
          config.environment.systemPath
      )
    )
  );
  home = config.home-manager.users.${user.name};
  keyboardBacklight = {
    autoBrightness = true;
    idleDimming = true;
    idleDimTime = 300;
  };
  loginShell = "/run/current-system/sw${nushell.shellPath}";
  nushell = home.programs.nushell.package;
  runAsUser = command: ''
    launchctl asuser "$(id -u -- ${lib.escapeShellArg user.name})" sudo --user=${lib.escapeShellArg user.name} -- ${command}
  '';
  runAsUserShell = script: runAsUser "/bin/sh -c ${lib.escapeShellArg script}";
  toCliBool = value: if value then "1" else "0";
  userRecord = lib.escapeShellArg "/Users/${user.name}";
in
{
  environment.shells = [ nushell ];
  programs.zsh.enable = true;

  system.activationScripts.postActivation.text = lib.mkBefore ''
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -a ${toCliBool keyboardBacklight.autoBrightness}"}
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -s ${
      toCliBool (!keyboardBacklight.idleDimming)
    }"}
    ${runAsUser "${macBrightnessctl}/bin/mac-brightnessctl -t ${toString keyboardBacklight.idleDimTime}"}

    if [ "$(dscl . -read ${userRecord} UserShell 2>/dev/null)" != ${lib.escapeShellArg "UserShell: ${loginShell}"} ]; then
      dscl . -create ${userRecord} UserShell ${lib.escapeShellArg loginShell}
    fi

    ${runAsUserShell ''
      /usr/bin/defaults delete com.apple.inputmethod.CoreChineseEngineFramework 2>/dev/null || true
      /usr/bin/defaults delete com.apple.speech.recognition.AppleSpeechRecognition.prefs 2>/dev/null || true
      /usr/bin/killall TextInputMenuAgent TextInputSwitcher cfprefsd SystemUIServer 2>/dev/null || true
    ''}
  '';

  system.activationScripts.preActivation.text = ''
    currentGuiPath=$(/usr/libexec/PlistBuddy -c 'Print :PathEnvironmentVariable' /private/var/db/com.apple.xpc.launchd/config/user.plist 2>/dev/null || true)
    if [ "$currentGuiPath" != ${lib.escapeShellArg guiPath} ]; then
      /bin/launchctl config user path ${lib.escapeShellArg guiPath}
    fi
    ${runAsUser "/bin/launchctl setenv PATH ${lib.escapeShellArg guiPath}"}
  '';

  users.users.${user.name}.shell = nushell;
}
