{ ... }:

{
  flake.nixosModules.minecraft =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.mySystem.games.minecraft;
    in
    {
      options.mySystem.games.minecraft.enable = lib.mkEnableOption "Minecraft and its Launchers";

      config = lib.mkIf cfg.enable {
        home-manager.users.shonh.home.packages = with pkgs; [
          (prismlauncher.override {
            jdks = [
              temurin-jre-bin-8
              temurin-jre-bin-17
              temurin-jre-bin-21
              temurin-jre-bin-25
            ];
          })
          zenity
        ];
        home-manager.users.shonh.home.file.".local/lib/libSDL3.so".source =
          "${pkgs.sdl3.lib}/lib/libSDL3.so";
      };
    };
}
