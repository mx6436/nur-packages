{
  fetchFromGitHub,
  fetchurl,
  lib,
  libGL,
  libpcap,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  makeDesktopItem,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  wayland,
}:

let
  manifest = lib.importJSON ./manifest.json;

  baseUrl = "https://gitlab.com/Dimbreath/animegamedata2/-/raw/${manifest.gameDataRev}";

  gameData = lib.mapAttrsToList (
    name: hash:
    let
      dir = if name == "TextMap_MediumEN.json" then "TextMap" else "ExcelBinOutput";
    in
    {
      inherit dir name;
      file = fetchurl {
        url = "${baseUrl}/${dir}/${name}";
        inherit hash;
      };
    }
  ) manifest.files;

  desktopItem = makeDesktopItem {
    name = "irminsul";
    desktopName = "Irminsul";
    exec = "irminsul";
    icon = "irminsul";
    comment = "Data exporter for Genshin Impact";
    categories = [ "Utility" ];
  };
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "irminsul";
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "konkers";
    repo = "irminsul";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ldFrCRF0DlXivvQDhNuqPtSlUfEEi3DqTzsaJcODxYQ=";
  };

  cargoHash = "sha256-D1/uNbuR4g8BCD/hXA35TAQNBF4bU9WARNfRmSs3ysU=";

  patches = [ ./disable-self-update.patch ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libpcap
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    wayland
  ];

  buildFeatures = [ "pcap" ];

  env.IRMINSUL_GAME_DATA_REV = manifest.gameDataRev;

  postPatch = ''
    mkdir -p game-data/ExcelBinOutput game-data/TextMap
    ${lib.concatMapStrings (data: "ln -s ${data.file} game-data/${data.dir}/${data.name}\n") gameData}

    patch -d "$cargoDepsCopy"/source-git-*/anime-game-data-* -p1 < ${./fix-local-source.patch}
  '';

  preBuild = ''
    export IRMINSUL_GAME_DATA_DIR="$PWD/game-data"
  '';

  postInstall = ''
    install -Dm644 ${desktopItem}/share/applications/irminsul.desktop $out/share/applications/irminsul.desktop
    install -Dm644 assets/icon-256.png $out/share/icons/hicolor/256x256/apps/irminsul.png
  '';

  # winit dlopen()s the Wayland/X11/GL libraries, so they need an rpath.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/irminsul \
      --add-rpath ${
        lib.makeLibraryPath [
          libGL
          libx11
          libxcb
          libxcursor
          libxi
          libxkbcommon
          wayland
        ]
      }
  '';

  passthru.updateScript = ./update.fish;

  meta = {
    description = "Data exporter for Genshin Impact";
    homepage = "https://github.com/konkers/irminsul";
    changelog = "https://github.com/konkers/irminsul/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "irminsul";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
