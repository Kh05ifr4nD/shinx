{ flake, ... }: {
  imports = [
    ../base
    flake.inputs.self.lib.shinx.homeModules.gui
  ];
}
