args@{ inputs, settings }:
{
  den.aspects = {
    base.darwin = import ./base args;
    font.darwin = import ./font.nix inputs;
    guiForSingBox.darwin = import ./guiForSingBox settings;
    homebrew.darwin = import ./homebrew.nix args;
    sops.darwin = import ./sops.nix args;
  };
}
