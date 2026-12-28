# Plasma settings that every theme shares.
{ config, ... }:
{
  programs.plasma = {
    enable = true;

    # Only the shortcuts that differ from Plasma's defaults.
    shortcuts = {
      "com.mitchellh.ghostty"."SHIFT+CTRL+ALT+LOGO+t" = [ ];
      kwin = {
        "Kill Window" = [
          "Ctrl+Alt+Q"
          "Meta+Ctrl+Esc"
        ];
        "Window Close" = [
          "Alt+F4"
          "Ctrl+Alt+W"
        ];
        "Window Fullscreen" = "Meta+Shift+F";
        "Window Move Center" = "Meta+Shift+C";
      };
      plasmashell = {
        clipboard_action = "Meta+Ctrl+X";
        "next activity" = "Meta+A";
        "previous activity" = "Meta+Shift+A";
      };
    };

    kscreenlocker = {
      autoLock = false;
      lockOnResume = false;
      passwordRequiredDelay = 60;
      timeout = 0;
    };

    configFile = {
      dolphinrc = {
        DetailsMode.PreviewSize = 64;
        General = {
          EditableUrl = true;
          ShowStatusBar = "FullWidth";
        };
      };
      kcminputrc."Libinput/13188/11/System76 Thelio Io 2".NaturalScroll = false;
      kded5rc = {
        Module-browserintegrationreminder.autoload = false;
        Module-device_automounter.autoload = true;
      };
      kdeglobals = {
        General.BrowserApplication = "brave-browser.desktop";
        KDE.ShowDeleteCommand = false;
        "KFileDialog Settings" = {
          "Allow Expansion" = false;
          "Automatically select filename extension" = true;
          "Breadcrumb Navigation" = false;
          "Decoration position" = 2;
          "Show Full Path" = false;
          "Show Inline Previews" = true;
          "Show Preview" = false;
          "Show Speedbar" = true;
          "Show hidden files" = true;
          "Sort by" = "Name";
          "Sort directories first" = true;
          "Sort hidden files last" = false;
          "Sort reversed" = false;
          "Speedbar Width" = 166;
          "View Style" = "DetailTree";
        };
        PreviewSettings = {
          EnableRemoteFolderThumbnail = false;
          MaximumRemoteSize = 0;
        };
      };
      kiorc = {
        Confirmations = {
          ConfirmDelete = true;
          ConfirmEmptyTrash = true;
          ConfirmTrash = false;
        };
        "Executable scripts".behaviourOnLaunch = "alwaysAsk";
      };
      kservicemenurc.Show.hidefileitemaction = false;
      ksmserverrc.General.loginMode = "emptySession";
      ktrashrc."\\/home\\/${config.home.username}\\/.local\\/share\\/Trash" = {
        Days = 7;
        LimitReachedAction = 0;
        Percent = 10;
        UseSizeLimit = true;
        UseTimeLimit = true;
      };
      kwinrc = {
        Desktops = {
          Name_1 = "Desktop 3";
          Number = 2;
          Rows = 1;
        };
        Plugins = {
          fadedesktopEnabled = true;
          slideEnabled = false;
        };
        Windows_HDR = {
          MaxFrameAverage = 0;
          MaxLuminance = 1510;
          Reference = 350;
        };
        Xwayland = {
          XwaylandEavesdrops = "Modifiers";
          XwaylandEisNoPrompt = true;
        };
      };
      plasma-localerc.Formats.LANG = "en_US.UTF-8";
      powerdevilrc = {
        "AC/Performance".PowerProfile = "power-saver";
        "AC/SuspendAndShutdown".AutoSuspendAction = 0;
      };
    };

    # KWin owns the display config file, so set the TV through its API. Runs
    # once per change to this text. kscreen-doctor succeeds even for a missing
    # output, so the grep is what makes the next login try again.
    startup.startupScript.display.text = ''
      kscreen-doctor --outputs | grep -q HDMI-A-1
      kscreen-doctor \
        output.HDMI-A-1.mode.3840x2160@120 \
        output.HDMI-A-1.scale.2 \
        output.HDMI-A-1.hdr.enable \
        output.HDMI-A-1.wcg.enable \
        output.HDMI-A-1.sdr-brightness.200
    '';
  };
}
