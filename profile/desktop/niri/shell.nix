{
  config,
  pkgs,
  ...
}:

let
  p = config.retro.palette;

  # Nix owns the colours; the QML reads them from this generated singleton.
  configQml = pkgs.writeText "Config.qml" ''
    pragma Singleton

    import QtQuick
    import Quickshell

    Singleton {
        readonly property color bg: "${p.bg}"
        readonly property color panel: "${p.panel}"
        readonly property color dim: "${p.dim}"
        readonly property color mid: "${p.mid}"
        readonly property color fg: "${p.fg}"
        readonly property color hot: "${p.hot}"
        readonly property color alert: "${p.alert}"
        readonly property var terminal: ${builtins.toJSON config.retro.terminal}
    }
  '';

  retroShell = pkgs.runCommandLocal "retro-shell" { } ''
    cp -r ${./retro/shell} $out
    chmod -R u+w $out
    cp ${configQml} $out/Config.qml
  '';
in
{
  # Started by niri (exec-once.nix), so it only runs in the niri session.
  programs.quickshell = {
    enable = true;
    configs.retro = retroShell;
    activeConfig = "retro";
  };

  fonts.fontconfig.enable = true;
  home.packages = [ pkgs.glasstty-ttf ];
}
