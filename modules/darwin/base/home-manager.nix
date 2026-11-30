{
  config,
  flake,
  lib,
  ...
}:
let
  inherit (flake.config) user;
in
{
  options.modules.home = {
    imports = lib.mkOption {
      default = [ ];
      description = "Additional Home Manager imports to append for the primary user";
      type = lib.types.listOf lib.types.anything;
    };

    stateVersion = lib.mkOption {
      default = "26.05";
      description = "Home Manager state version for the primary user";
      type = lib.types.str;
    };
  };

  config.home-manager = {
    backupFileExtension = "backup";
    users.${user.name} = {
      home.stateVersion = config.modules.home.stateVersion;
      home.file.".hammerspoon/init.lua".text = ''
        hs.autoLaunch(true)

        local pause = [==[ObjC.import("Cocoa");
        $.NSBundle.bundleWithPath("/System/Library/PrivateFrameworks/MediaRemote.framework").load;
        ObjC.bindFunction("MRMediaRemoteSendCommand", ["bool", ["unsigned int", "void *"]]);
        $.MRMediaRemoteSendCommand(1, $());]==]

        local function defaultUID()
          local d = hs.audiodevice.defaultOutputDevice()
          return d and d:uid()
        end

        local last = defaultUID()

        hs.audiodevice.watcher.setCallback(function()
          if last and not hs.audiodevice.findDeviceByUID(last) then
            hs.timer.doAfter(0.5, function() hs.osascript.javascript(pause) end)
          end
          last = defaultUID()
        end)

        hs.audiodevice.watcher.start()
      '';
      imports = [ (flake.inputs.self + /configurations/home/base) ] ++ config.modules.home.imports;
    };
  };
}
