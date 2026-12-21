{ lib, pkgs, ... }:
{
  home = {
    file = {
      ".config/nvim" = {
        source = ../../files/nvim;
        recursive = true;
      };

      ".config/karabiner/karabiner.json" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        source = ../../files/karabiner.json;
      };
    };
  };
}
