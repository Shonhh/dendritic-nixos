{ ... }:

{
  flake.nixosModules.olympus =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.mySystem.games.olympus;
    in
    {
      options.mySystem.games.olympus.enable = lib.mkEnableOption "Celeste Mod Manager";

      config = lib.mkIf cfg.enable {
        home-manager.users.shonh.home.packages = with pkgs; [
          olympus
        ];
      };
    };
}
