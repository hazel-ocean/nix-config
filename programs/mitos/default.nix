{ pkgs, lib, ... }:
let
  shared = import ../helix/shared.nix pkgs;
  mitos-themes-dir = "${pkgs.mitos.MITOS_DEFAULT_RUNTIME}/themes";

  mkTransCustomThemes =
    pkgs.runCommandLocal "mitos-transcust-themes"
      {
        buildInputs = [ pkgs.nushell ];
      }
      ''
        mkdir $out
        nu ${../helix/setup/make-custom-themes.nu} ${mitos-themes-dir} $out
      '';

  # The flake package has no wrapper, so the language servers go on PATH here.
  mitos-wrapped =
    pkgs.symlinkJoin {
      name = "mitos-wrapped";
      paths = [ pkgs.mitos ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/ms \
          --suffix PATH : ${lib.makeBinPath shared.extraPackages}
      '';
      inherit (pkgs.mitos) meta;
    };

  config = {
    theme = {
      light = pkgs.theme.mitos.light;
      dark = pkgs.theme.mitos.dark;
      fallback = pkgs.theme.mitos.fallback;
    };

    editor = {
      line-number = "relative";
      soft-wrap.enable = true;
      bufferline.show = "multiple";

      diagnostics = {
        # Minimum severity to show a diagnostic after the end of a line:
        end-of-line.severity = "hint";
        inline = {
          # Minimum severity to show a diagnostic on the primary cursor's line.
          # Note that `cursor-line` diagnostics are hidden in insert mode.
          cursor-line = "error";
          # Minimum severity to show a diagnostic on other lines:
          other-lines = "error";
        };
      };
    };

    keys = lib.recursiveUpdate shared.keys {
      normal.space.f = "file_picker_in_current_working_directory";
    };
  };
in
{
  home.packages = [ mitos-wrapped ];

  home.file.".config/mitos/themes" = {
    source = mkTransCustomThemes;
    recursive = true;
    force = true;
  };

  xdg.configFile."mitos/config.toml".source =
    (pkgs.formats.toml { }).generate "mitos-config.toml" config;

  xdg.configFile."mitos/languages.toml".text = shared.languagesToml;
}
