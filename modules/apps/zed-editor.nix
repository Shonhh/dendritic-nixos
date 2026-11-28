{ ... }:

{
  flake.nixosModules.zed =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.mySystem.apps.zed;

      navigationBindings = {
        "space f f" = "file_finder::Toggle";
        "space f g" = "project_search::SearchInNew";
        "space f e" = "project_panel::ToggleFocus";
        "space e" = "workspace::ToggleRightDock";
        "space space" = "command_palette::Toggle";
      };
    in
    {
      options.mySystem.apps.zed.enable = lib.mkEnableOption "Zed Editor";

      config = lib.mkIf cfg.enable {
        home-manager.users.shonh = {
          stylix.targets.zed.colors.enable = true;

          programs.zed-editor = {
            enable = true;

            extensions = [
              "Colored Zed Icons Theme"
              "CSV"
              "Git Firefly"
              "HTML"
              "Java"
              "Lua"
              "Make"
              "Markdown Oxide"
              "Nix"
              "TOML"
            ];

            userSettings = {
              soft_wrap = "prefer_line";
              show_wrap_guides = true;
              tab_size = 4;
              cli_default_open_behavior = "existing_window";

              vim_mode = true;
              vim.toggle_relative_line_numbers = false;
              relative_line_numbers = "enabled";

              collaboration_panel.dock = "left";
              git_panel.dock = "left";

              outline_panel = {
                dock = "left";
                button = true;
              };

              project_panel = {
                dock = "right";
                button = true;
              };

              languages = {
                C = {
                  prettier.allowed = false;
                  inlay_hints.enabled = false;
                };

                Nix = {
                  formatter.external.command = "nixfmt";
                  language_servers = [
                    "nixd"
                    "!nil"
                  ];
                };
              };

              ssh_connections = [
                {
                  host = "grape-nuts.cs.utexas.edu";
                  args = [ ];
                  projects = map (path: { paths = [ path ]; }) [
                    "/u/shonh"
                    "/u/shonh/ci-lab-Shonhh"
                    "/u/shonh/mm-lab-Shonhh"
                    "/u/shonh/pintos"
                    "/u/shonh/project-1/./"
                    "/u/shonh/project-2"
                    "/u/shonh/project-3"
                    "/u/shonh/scratchpad"
                    "/u/shonh/se-lab-slab"
                    "/u/shonh/shared-repo-round1-Shonhh"
                    "/u/shonh/shell_project"
                    "/u/shonh/thread_race"
                  ];
                }
                {
                  host = "grape-nuts.cs.utexas.edu";
                  username = "shonh";
                  args = [ ];
                  projects = [ ];
                }
              ];

              edit_predictions.mode = "eager";

              window_decorations = "client";
              use_system_window_tabs = false;
              bottom_dock_layout = "contained";

              tab_bar = {
                show = true;
                show_nav_history_buttons = false;
                show_tab_bar_buttons = false;
              };

              tabs = {
                git_status = false;
                file_icons = false;
              };

              title_bar = {
                show_sign_in = false;
                show_user_picture = false;
              };

              terminal = {
                shell = "system";
                button = true;
                font_family = config.stylix.fonts.monospace.name;
              };

              status_bar = {
                cursor_position_button = true;
                active_language_button = true;
              };

              diagnostics.inline.enabled = true;
              prettier.allowed = false;
              colorize_brackets = true;
              inlay_hints.enabled = false;

              indent_guides = {
                background_coloring = "disabled";
                coloring = "indent_aware";
              };

              toolbar = {
                agent_review = false;
                code_actions = false;
                quick_actions = true;
                breadcrumbs = true;
              };

              minimap = {
                max_width_columns = 100;
                thumb = "always";
                show = "auto";
              };

              scrollbar.axes = {
                horizontal = true;
                vertical = true;
              };

              sticky_scroll.enabled = false;
              autosave = "off";
              buffer_line_height = "comfortable";
              use_system_prompts = true;
              use_system_path_prompts = true;

              telemetry = {
                diagnostics = false;
                metrics = false;
              };

              icon_theme = "Colored Zed Icons Theme Dark";
              buffer_font_family = config.stylix.fonts.monospace.name;
              buffer_font_size = lib.mkForce 16.0;
              ui_font_family = config.stylix.fonts.sansSerif.name;
              ui_font_size = lib.mkForce 16.0;

              lsp.clangd.binary.arguments = [
                "-j=2"
                "--pch-storage=memory"
                "--query-driver=/usr/bin/gcc"
              ];

              which_key = {
                enabled = true;
                delay_ms = 400;
              };

              theme_overrides =
                let
                  palette = config.lib.stylix.colors;

                  brighten =
                    hex:
                    let
                      saturation = 2.00;
                      brightness = 1.20;

                      channels = map (offset: lib.fromHexString (builtins.substring offset 2 hex)) [
                        0
                        2
                        4
                      ];

                      lowest = lib.foldl' lib.min 255 channels;
                      highest = lib.foldl' lib.max 0 channels;
                      midpoint = (lowest + highest) / 2.0;

                      adjust =
                        channel:
                        let
                          saturated = midpoint + (channel - midpoint) * saturation;
                          result = builtins.floor (saturated * brightness);
                          clamped = lib.max 0 (lib.min 255 result);
                        in
                        lib.fixedWidthString 2 "0" (lib.toHexString clamped);
                    in
                    "#" + lib.concatMapStrings adjust channels;

                  c =
                    palette.withHashtag
                    // lib.genAttrs [
                      "base08"
                      "base09"
                      "base0A"
                      "base0B"
                      "base0C"
                      "base0D"
                      "base0E"
                      "base0F"
                    ] (name: brighten palette.${name});

                  darken =
                    hex:
                    "#"
                    +
                      lib.concatMapStrings
                        (
                          offset:
                          let
                            channel = lib.fromHexString (builtins.substring offset 2 hex);
                            shaded = lib.toHexString (builtins.floor (channel * 0.60));
                          in
                          lib.fixedWidthString 2 "0" shaded
                        )
                        [
                          0
                          2
                          4
                        ];

                  editorBackground = if config.stylix.polarity == "dark" then darken palette.base00 else c.base00;

                  uiSurface = if config.stylix.polarity == "dark" then darken palette.base01 else c.base01;

                  uiForeground = brighten palette.base05;
                  uiMuted = brighten palette.base04;
                in
                {
                  "Base16 ${palette.scheme-name}" = {
                    "background" = editorBackground;
                    "panel.background" = editorBackground;
                    "title_bar.background" = editorBackground;
                    "title_bar.inactive_background" = editorBackground;
                    "toolbar.background" = editorBackground;
                    "status_bar.background" = editorBackground;
                    "tab_bar.background" = editorBackground;

                    "surface.background" = uiSurface;
                    "elevated_surface.background" = uiSurface;
                    "tab.inactive_background" = uiSurface;
                    "tab.active_background" = editorBackground;

                    "editor.background" = editorBackground;
                    "editor.gutter.background" = editorBackground;
                    "editor.active_line.background" = uiSurface;

                    "text" = uiForeground;
                    "text.muted" = uiMuted;
                    "text.placeholder" = uiMuted;
                    "text.accent" = c.base0D;

                    "icon" = uiForeground;
                    "icon.muted" = uiMuted;
                    "icon.placeholder" = uiMuted;
                    "icon.accent" = c.base0D;

                    "modified" = c.base0A;
                    "created" = c.base0B;
                    "deleted" = c.base08;
                    "renamed" = c.base0D;
                    "conflict" = c.base09;
                    "ignored" = uiMuted;
                    "hidden" = uiMuted;

                    syntax = {
                      "variable".color = c.base0D;
                      "variable.parameter".color = c.base0D;
                      "variable.member".color = c.base0D;
                      "variable.special".color = c.base0D;
                      "property".color = c.base0D;

                      "function".color = c.base0A;
                      "function.builtin".color = c.base0A;
                      "function.method".color = c.base0A;

                      "type".color = c.base0B;
                      "type.builtin".color = c.base0B;
                      "constructor".color = c.base0B;
                      "namespace".color = c.base0B;
                      "variant".color = c.base0B;

                      "keyword".color = c.base08;
                      "keyword.function".color = c.base08;
                      "keyword.modifier".color = c.base08;

                      "constant".color = c.base0E;
                      "number".color = c.base0E;
                      "boolean".color = c.base0E;

                      "attribute".color = c.base09;
                      "preproc".color = c.base09;

                      "string".color = c.base0B;
                      "string.special".color = c.base0C;
                      "string.escape".color = c.base09;

                      "operator".color = c.base05;
                      "punctuation".color = c.base05;
                      "punctuation.delimiter".color = c.base05;
                      "punctuation.bracket".color = c.base05;

                      "comment".color = c.base03;
                      "comment.doc".color = c.base03;
                    };
                  };
                };
            };

            userTasks = [
              {
                label = "Rust: Run";
                command = "cargo run";
                cwd = "$ZED_WORKTREE_ROOT";
                use_new_terminal = false;
                allow_concurrent_runs = false;
                reveal = "always";
              }
              {
                label = "C: Run All";
                command = "gcc *.c -o main && ./main";
                use_new_terminal = false;
                allow_concurrent_runs = false;
                reveal = "always";
              }
              {
                label = "C: Make Run";
                command = "make run";
                cwd = "$ZED_WORKTREE_ROOT";
                use_new_terminal = false;
                allow_concurrent_runs = false;
                reveal = "always";
              }
            ];

            userKeymaps = [
              {
                context = "Workspace";
                bindings = {
                  "ctrl-n" = "task::Spawn";
                  "ctrl-alt-n" = "task::Rerun";
                };
              }
              {
                context = "vim_mode == normal && !menu";
                bindings = navigationBindings // {
                  "space" = null;
                  "space f b" = "tab_switcher::Toggle";
                  "space w" = "workspace::Save";
                  "space g g" = "git_panel::ToggleFocus"; # Open or focus the Git panel
                  "space g d" = "git::Diff"; # Review project changes
                  "space g a" = "git::StageAll"; # Stage all changes in the active repo
                  "space g u" = "git::UnstageAll"; # Unstage without discarding edits
                  "space g c" = "git::ExpandCommitEditor"; # Open the commit message editor
                  "space g f" = "git::Fetch";
                  "space g l" = "git::Pull";
                  "space g p" = "git::Push";
                  "space t t" = "terminal_panel::ToggleFocus";
                  "space t r" = "task::Spawn";
                  "space t l" = "task::Rerun";
                };
              }
              {
                context = "EmptyPane && !menu";
                bindings = navigationBindings;
              }
            ];
          };
        };
      };
    };
}
