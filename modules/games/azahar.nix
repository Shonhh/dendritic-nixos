{ ... }:

{
  flake.nixosModules.azahar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.mySystem.games.azahar;
    in
    {
      options.mySystem.games.azahar.enable =
        lib.mkEnableOption "Azahar/melonDS Nintendo 3DS/DS emulators";

      config = lib.mkIf cfg.enable {
        home-manager.users.shonh.home.packages = with pkgs; [
          azahar
          melonDS
        ];
      };
    };
}
