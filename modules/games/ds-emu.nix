{ ... }:

{
  flake.nixosModules.ds-emu =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.mySystem.games.ds-emu;
    in
    {
      options.mySystem.games.ds-emu.enable =
        lib.mkEnableOption "Azahar/melonDS Nintendo 3DS/DS emulators";

      config = lib.mkIf cfg.enable {
        home-manager.users.shonh.home.packages = with pkgs; [
          azahar
          melonds
        ];
      };
    };
}
