{ appimageTools, fetchurl, symlinkJoin, writeShellScriptBin, makeDesktopItem }:
let
  version = "0.23.4.1";
  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-x86_64.AppImage";
    hash = "sha256-6ZR36v3U5pecXNxpZRzKapBGi9h7g8PgeKO6KVoDaZs=";
  };
  image = appimageTools.wrapType2 { pname = "helium"; inherit src version; };
  files = appimageTools.extract { pname = "helium"; inherit src version; };
  launcher = writeShellScriptBin "helium" ''
    if [ "$#" -eq 0 ]; then set -- "file://${./start.html}"; fi
    exec ${image}/bin/helium --ozone-platform=wayland --force-dark-mode "$@"
  '';
  desktop = makeDesktopItem {
    name = "helium";
    desktopName = "Helium";
    exec = "helium %U";
    icon = "${files}/helium.png";
    categories = [ "Network" "WebBrowser" ];
    mimeTypes = [ "text/html" "x-scheme-handler/http" "x-scheme-handler/https" ];
  };
in symlinkJoin { name = "helium-${version}"; paths = [ launcher desktop ]; }
