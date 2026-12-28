{
  inputs,
  lib,
  pkgs,
}:
let
  package = pkgs.callPackage "${inputs.plasma-themes}/commonality-sol/package.nix" { };

  # The profile path, so a rebuilt package does not re-run the desktop scripts.
  wallpapers = "/run/current-system/sw/share/wallpapers/commonality-sol";
  sol = "commonality-sol.png";
  cat = "cat-vibin.png";

  favorites = map (app: "applications:${app}.desktop") [
    "systemsettings"
    "org.kde.dolphin"
    "org.jellyfin.JellyfinDesktop"
    "firefox"
    "com.vysp3r.ProtonPlus"
    "steam"
    "com.heroicgameslauncher.hgl"
    "com.usebottles.bottles"
    "de.feschber.LanMouse"
    "org.kde.kontact"
  ];
  # What Plasma pins on a fresh account.
  unwantedFavorites = [
    "preferred://browser"
    "applications:org.kde.discover.desktop"
  ];

  uiFont = size: "GohuFont 11 Nerd Font,${toString size},-1,5,500,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0";
in
{
  inherit package;

  loginConfig = ''
    [Greeter][Wallpaper][org.kde.image][General]
    Image=file://${wallpapers}/${cat}
  '';

  home = {
    xdg.dataFile."dbus-1/services/org.kde.LogoutPrompt.service".source =
      pkgs.callPackage ./logout-wallpaper.nix
        { wallpaper = "${package}/share/wallpapers/commonality-sol/${sol}"; };

    programs.plasma = {
      workspace = {
        theme = "commonalitysol";
        colorScheme = "CommonalitySolV2";
        iconTheme = "Memphis98";
        widgetStyle = "Windows";
        cursor = {
          theme = "ModernXP2";
          size = 32;
        };
        splashScreen = {
          theme = "Reactionary98";
          engine = "KSplashQML";
        };
        windowDecorations = {
          library = "org.kde.kwin.aurorae.v2";
          theme = "__aurorae__svg__commonalitysol";
        };
        wallpaper = "${wallpapers}/${cat}";
      };

      kscreenlocker.appearance.wallpaper = "${wallpapers}/${sol}";

      configFile = {
        kdeglobals = {
          General = {
            AccentColor = "255,146,211";
            LastUsedCustomAccentColor = "255,146,211";
            XftAntialias = true;
            XftHintStyle = "hintslight";
            XftSubPixel = "rgb";
            fixed = "Maple Mono NF,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0";
            font = uiFont 10;
            menuFont = uiFont 10;
            smallestReadableFont = uiFont 8;
            toolBarFont = uiFont 10;
          };
          WM.activeFont = uiFont 10;
        };
        kscreenlockerrc."Greeter/LnF/General".hideClockWhenIdle = true;
      };

      panels = [
        {
          location = "bottom";
          alignment = "center";
          height = 46;
          minLength = 389;
          maxLength = 1517;
          floating = true;
          hiding = "dodgewindows";
          widgets = [
            {
              name = "org.kde.plasma.kickoff";
              config = {
                General = {
                  icon = "computer";
                  systemFavorites = "suspend\\,hibernate\\,reboot\\,shutdown";
                };
              };
            }
            {
              name = "org.kde.plasma.taskmanager";
              config.General = {
                fill = false;
                highlightWindows = true;
                launchers = [ "applications:org.kde.dolphin.desktop" ];
                onlyGroupWhenFull = false;
                taskMaxWidth = "Narrow";
              };
            }
            {
              name = "org.kde.plasma.panelspacer";
              config.General = {
                expanding = false;
                length = 340;
              };
            }
            "org.kde.plasma.pager"
            {
              name = "org.kde.plasma.systemtray";
              config.General = {
                iconSpacing = 1;
                extraItems = map (item: "org.kde.${item}") [
                  "plasma.notifications"
                  "plasma.devicenotifier"
                  "plasma.manage-inputmethod"
                  "plasma.mediacontroller"
                  "plasma.cameraindicator"
                  "plasma.keyboardlayout"
                  "plasma.bluetooth"
                  "kscreen"
                  "plasma.keyboardindicator"
                  "plasma.clipboard"
                  "plasma.brightness"
                  "plasma.volume"
                  "plasma.networkmanagement"
                  "plasma.trash"
                  "plasma.weather"
                  "plasma.printmanager"
                  "plasma.battery"
                  "merkuro.contact.applet"
                  "plasma.dwellclicker"
                ];
                scaleIconsToFit = true;
                shownItems = [
                  "heroic_status_icon_1"
                  "org.kde.plasma.battery"
                ];
                hiddenItems = [
                  "org.kde.plasma.clipboard"
                  "org.kde.plasma.brightness"
                  "1Password_status_icon_1"
                  "org.kde.plasma.weather"
                  "org.kde.plasma.printmanager"
                ];
              };
            }
          ];
        }
      ];

      desktop.widgets = [
        {
          name = "org.kde.plasma.digitalclock";
          position = {
            horizontal = 1744;
            vertical = 944;
          };
          size = {
            width = 80;
            height = 64;
          };
          config.Appearance = {
            dateFormat = "longDate";
            fontFamily = "Unifont [GNU ]";
            fontWeight = 400;
            showDate = false;
            showSeconds = "Never";
            use24hFormat = 2;
          };
        }
      ];

      startup = {
        # Needs the widget ids, so it runs after the panel exists.
        desktopScript.widget_state = {
          priority = 4;
          text = ''
            const favorites = ${builtins.toJSON (lib.concatStringsSep "," favorites)};
            const layout = ConfigFile("plasma-org.kde.plasma.desktop-appletsrc");

            for (const containment of panels()) {
              for (const widget of containment.widgets()) {
                // Kickoff keys the order of its favorites by widget id.
                if (widget.type === "org.kde.plasma.kickoff") {
                  for (const scope of ["global", currentActivity()]) {
                    const stats = ConfigFile("kactivitymanagerd-statsrc");
                    stats.group = `Favorites-''${widget.type}.favorites.instance-''${widget.id}-''${scope}`;
                    stats.writeEntry("ordering", favorites);
                  }
                }
                // The scripting API has no access to applets inside the tray.
                if (widget.type === "org.kde.plasma.systemtray") {
                  const path = ["Containments", containment.id, "Applets", widget.id, "Applets"];
                  const applets = path.reduce((parent, group) => ConfigFile(parent, String(group)), layout);
                  for (const id of applets.groupList) {
                    const applet = ConfigFile(applets, id);
                    if (applet.readEntry("plugin") === "org.kde.plasma.volume") {
                      const general = ConfigFile(ConfigFile(applet, "Configuration"), "General");
                      general.writeEntry("showVirtualDevices", true);
                    }
                  }
                }
              }
            }
          '';
        };

        # Favorites live in the activity manager's database, shared by every
        # launcher. Plasma reads the order only when it starts.
        startupScript.favorites = {
          priority = 5;
          restartServices = [ "plasma-plasmashell" ];
          text =
            let
              call =
                method: resource:
                "qdbus org.kde.ActivityManager /ActivityManager/Resources/Linking "
                + "org.kde.ActivityManager.ResourcesLinking.${method} "
                + "org.kde.plasma.favorites.applications ${lib.escapeShellArg resource} :global";
            in
            lib.concatLines (
              # New links go last, so unlink first to get this exact order.
              map (call "UnlinkResourceFromActivity") (unwantedFavorites ++ favorites)
              ++ map (call "LinkResourceToActivity") favorites
            );
        };
      };
    };
  };
}
