{ pkgs, ... }:
let
  shared = import ./shared.nix pkgs;
  helix-themes-dir = "${pkgs.helix-unwrapped.HELIX_DEFAULT_RUNTIME}/themes";

  mkTransCustomThemes =
    pkgs.runCommandLocal "helix-transcust-themes"
      {
        buildInputs = [
          pkgs.nushell
          pkgs.helix
        ];
      }
      ''
        mkdir $out
        echo ${helix-themes-dir}
        nu ${./setup/make-custom-themes.nu} ${helix-themes-dir} $out
      '';
in
{
  home.file.".config/helix/themes" = {
    source = mkTransCustomThemes;
    # target = ".config/helix";
    recursive = true;
    force = true;
  };

  xdg.configFile."helix/languages.toml".text = shared.languagesToml;

  programs.helix = {
    enable = true;
    package = pkgs.helix-latest;
    defaultEditor = true;

    inherit (shared) extraPackages;

    settings = {
      theme = {
        light = pkgs.theme.helix.light;
        dark = pkgs.theme.helix.dark;
        fallback = pkgs.theme.helix.fallback;
      };

      editor = {
        line-number = "relative";
        soft-wrap.enable = true;
        bufferline = "multiple";

        # Minimum severity to show a diagnostic after the end of a line:
        end-of-line-diagnostics = "hint";
        inline-diagnostics = {
          # Minimum severity to show a diagnostic on the primary cursor's line.
          # Note that `cursor-line` diagnostics are hidden in insert mode.
          cursor-line = "error";
          # Minimum severity to show a diagnostic on other lines:
          other-lines = "error";
        };
      };

      inherit (shared) keys;
    };
  };
}
