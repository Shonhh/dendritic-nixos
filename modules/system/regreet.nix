{ ... }:

{
  flake.nixosModules.regreet =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.mySystem.system.regreet;

      background =
        pkgs.runCommand "regreet-charcoal.png"
          {
            nativeBuildInputs = [ pkgs.imagemagick ];
          }
          ''
            magick -size 16x16 \
              "xc:#${config.lib.stylix.colors.base00}" \
              "PNG24:$out"
          '';
    in
    {
      options.mySystem.system.regreet.enable = lib.mkEnableOption "ReGreet Login Manager";

      config = lib.mkIf cfg.enable {
        stylix.targets.regreet.enable = false;
        security.pam.services.greetd.enableGnomeKeyring = true;

        services.displayManager.regreet = {
          enable = true;
          cageArgs = [
            "-s"
            "-m"
            "last"
          ];

          theme.name = "Adwaita";
          font = {
            inherit (config.stylix.fonts.sansSerif) name package;
            size = 16;
          };

          settings = {
            GTK.application_prefer_dark_theme = true;
            background = {
              path = lib.mkForce (toString background);
              fit = lib.mkForce "Fill";
            };
          };
        };

        systemd.services.greetd.serviceConfig = {
          StandardOutput = "journal";
          StandardError = "journal";
        };
      };
    };
}
