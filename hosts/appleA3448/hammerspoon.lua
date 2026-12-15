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
    hs.timer.doAfter(0.5, function()
      hs.osascript.javascript(pause)
    end)
  end
  last = defaultUID()
end)

hs.audiodevice.watcher.start()
