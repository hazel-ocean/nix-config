# Plasma rewrites its own settings files, so a theme leaves its values behind.
# When the theme changes, move those files to a backup. The next login then
# starts clean.
{ theme }:
{ lib, pkgs, ... }:
{
  home.activation.resetPlasmaTheme =
    lib.hm.dag.entryBetween [ "configure-plasma" ] [ "writeBoundary" ]
      ''
        plasmaState="''${XDG_STATE_HOME:-$HOME/.local/state}/plasma-theme"
        plasmaTheme=${lib.escapeShellArg theme}

        resetPlasma() {
          local backup
          backup="$plasmaState/backup-$(date +%Y%m%d-%H%M%S)"
          (
            cd "$HOME"
            shopt -s nullglob
            for file in \
              .config/dolphinrc \
              .config/gtk-{3,4}.0/settings.ini \
              .config/kactivitymanagerd* \
              .config/kcminputrc \
              .config/kded{5,6}rc \
              .config/kdedefaults \
              .config/kdeglobals \
              .config/kglobalshortcutsrc \
              .config/kiorc \
              .config/kscreenlockerrc \
              .config/kservicemenurc \
              .config/ksmserverrc \
              .config/ksplashrc \
              .config/ktrashrc \
              .config/kwinoutputconfig.json \
              .config/kwinrc \
              .config/kwinrulesrc \
              .config/plasma*rc \
              .config/powerdevilrc \
              .config/Trolltech.conf \
              .config/xsettingsd \
              .local/share/kactivitymanagerd \
              .local/share/plasma-manager/last_run_*; do
              [[ -e "$file" ]] || continue
              run mkdir -p "$backup/$(dirname "$file")"
              run mv "$file" "$backup/$file"
            done
          )
          run mkdir -p "$plasmaState"
          run install -m644 ${pkgs.writeText "plasma-theme-name" theme} "$plasmaState/current"
          noteEcho "Plasma theme: $plasmaTheme. Earlier settings, if any: $backup"
        }

        if [[ "$(cat "$plasmaState/current" 2>/dev/null)" != "$plasmaTheme" ]]; then
          # Plasma writes its settings back when it exits. This activation also
          # runs at boot, before anyone can log in.
          if ${pkgs.procps}/bin/pgrep -u "$(id -u)" -f 'bin/\.?plasmashell' >/dev/null; then
            warnEcho "Plasma is running. Reboot to finish the switch to theme '$plasmaTheme'."
          else
            resetPlasma
          fi
        fi
      '';
}
