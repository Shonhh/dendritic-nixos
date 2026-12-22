{ ... }:

{
  flake.nixosModules.clicker =
    { config, lib, pkgs, ... }:
    let
      cfg = config.mySystem.games.clicker;

      afkClick = pkgs.writeShellApplication {
        name = "afk-click";
        runtimeInputs = [ pkgs.ydotool pkgs.coreutils ];
        text = ''
          echo "Switch to the game now. Clicking starts in 5 seconds."
          echo "One left-click every 30 seconds. Ctrl+C in this terminal stops it."
          sleep 5

          while true; do
            ydotool click 0xC0
            sleep 30
          done
        '';
      };
    in
    {
      options.mySystem.games.clicker.enable =
        lib.mkEnableOption "Wayland-compatible autoclicker";

      config = lib.mkIf cfg.enable {
        programs.ydotool.enable = true;
        users.users.shonh.extraGroups = [ config.programs.ydotool.group ];
        home-manager.users.shonh.home.packages = [ afkClick ];
      };
    };
}
