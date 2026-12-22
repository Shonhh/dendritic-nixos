{ ... }:
{
  flake.nixosModules.profile-gaming =
    { config, lib, ... }:
    {
      options.mySystem.profiles.gaming.enable = lib.mkEnableOption "Shared gaming defaults";

      config = lib.mkIf config.mySystem.profiles.gaming.enable {
        mySystem = {
          # Game Launcher
          apps.steam.enable = lib.mkDefault true;
          games = {
            # Game Binaries/Launchers
            minecraft.enable = lib.mkDefault true;
            mkw-recomp.enable = true;

            # Emulators
            dolphin-emu.enable = lib.mkDefault true;
            eden.enable = lib.mkDefault true;
            lichii.enable = lib.mkDefault true;
            ds-emu.enable = lib.mkDefault true;

            # Mods
            r2modman.enable = lib.mkDefault true;
            olympus.enable = lib.mkDefault true;

            # Random
            clicker.enable = lib.mkDefault true;
          };
        };
      };
    };
}
