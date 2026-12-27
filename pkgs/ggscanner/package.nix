{
  copyDesktopItems,
  fetchFromGitHub,
  fetchurl,
  lib,
  libGL,
  libpcap,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  makeBinaryWrapper,
  makeDesktopItem,
  onnxruntime,
  openssl,
  pkg-config,
  rustPlatform,
  wayland,
  xdotool,
  zstd,
}:

let
  pname = "ggscanner";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "mx6436";
    repo = "GGScanner";
    rev = "87e39c4d81264f31b1a00948e55c68073b33bb41";
    hash = "sha256-fsYGIoroyDiwhfEks/7f980U28q3w4mE1qQKwoiue3M=";
  };

  lfsFiles = {
    "genshin/src/scanner/common/models/ch_PP-OCRv4_rec_infer.onnx" =
      "sha256-kCZmpi63/4prlUqLcGzdUuIktPMlhPMO6wMgLPajKuo=";
    "genshin/src/scanner/common/models/PP-OCRv5_mobile_rec.onnx" =
      "sha256-ys8Juzi4uhmOrpsFjqV52/zClMdqeRRBhOEWGovSgxQ=";
    "genshin/src/scanner/common/models/PP-OCRv6_tiny_rec.onnx" =
      "sha256-nvZ21u08iCVqLZLGQMRPJbDECUfhEbFLi+j1lAkVY+Y=";
    "yas/src/ocr/paddle_paddle_model/ch_PP-OCRv4_rec_infer.onnx" =
      "sha256-kCZmpi63/4prlUqLcGzdUuIktPMlhPMO6wMgLPajKuo=";
  };

  lfsSources = lib.mapAttrs (
    path: hash:
    fetchurl {
      url = "https://media.githubusercontent.com/media/mx6436/GGScanner/${src.rev}/${path}";
      inherit hash;
    }
  ) lfsFiles;

  runtimeLibs = [
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    wayland
    xdotool
    zstd
  ];

  desktopItem = makeDesktopItem {
    name = "ggscanner";
    desktopName = "GGScanner";
    exec = "GGScanner";
    icon = "ggscanner";
    comment = "Genshin Impact and Honkai: Star Rail inventory scanner";
    categories = [ "Utility" ];
  };
in

rustPlatform.buildRustPackage {
  inherit pname version src;

  cargoHash = "sha256-C8FsPqFGwze8d3dHTmDk2n9qCZU3xojiI3GQYq6lsrw=";

  nativeBuildInputs = [
    copyDesktopItems
    makeBinaryWrapper
    pkg-config
  ];

  desktopItems = [ desktopItem ];

  buildInputs = [
    libpcap
    openssl
  ]
  ++ runtimeLibs;

  buildFeatures = [ "capture" ];

  cargoBuildFlags = [
    "-p"
    "good_tools_app"
    "--bin"
    "GGScanner"
  ];

  doCheck = false;

  env.ORT_SKIP_DOWNLOAD = "1";

  postPatch = ''
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (path: file: ''
        install -Dm644 ${file} ${path}
      '') lfsSources
    )}
  '';

  postFixup = ''
    patchelf $out/bin/GGScanner \
      --add-rpath ${lib.makeLibraryPath runtimeLibs}

    wrapProgram $out/bin/GGScanner \
      --set-default ORT_DYLIB_PATH ${onnxruntime}/lib/libonnxruntime.so
  '';

  postInstall = ''
    install -Dm644 assets/icon_256.png $out/share/icons/hicolor/256x256/apps/ggscanner.png
  '';

  passthru.updateScript = ./update.fish;

  meta = {
    description = "Genshin Impact and Honkai: Star Rail inventory scanner";
    homepage = "https://github.com/mx6436/GGScanner";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    mainProgram = "GGScanner";
    platforms = lib.platforms.linux;
  };
}
