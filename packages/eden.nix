{ pkgs }:

let
  pname = "eden-nightly";
  version = "2026-11-29-ef22d01ad2";
  release = "v1795995219.ef22d01ad2";
  commit = "ef22d01ad2";

  src = pkgs.fetchurl {
    url = "https://nightly.eden-emu.dev/${release}/Eden-Linux-${commit}-amd64-clang-pgo.AppImage";
    hash = "sha256-Othf0srNxsvw91oCk9TbjwzwrmezH0rnzEBgvIjcpv0=";
  };

  contents =
    pkgs.runCommand "${pname}-${version}-extracted"
      {
        nativeBuildInputs = [ pkgs.dwarfs ];
      }
      ''
        mkdir -p "$out"
        dwarfsextract --input ${src} --output "$out" --image-offset auto
        chmod -R u+w "$out"
      '';
in
pkgs.appimageTools.wrapAppImage {
  inherit pname version;
  src = contents;

  extraPkgs =
    pkgs: with pkgs; [
      icu
      udev
    ];

  extraInstallCommands = ''
    install -m 444 -D ${contents}/*.desktop -t "$out/share/applications"

    sed -i \
      -e 's|^Exec=.*|Exec=env GAMEMODE_DISABLE=1 eden-nightly %f|' \
      -e '/^TryExec=/d' \
      -e 's|^Name=.*|Name=Eden Nightly|' \
      "$out"/share/applications/*.desktop

    if [ -d "${contents}/usr/share/icons" ]; then
      mkdir -p "$out/share/icons"
      cp -rL ${contents}/usr/share/icons/. "$out/share/icons/"
    fi
  '';
}
