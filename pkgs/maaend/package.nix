{
  callPackage,
  copyDesktopItems,
  fetchFromGitHub,
  lib,
  maa-framework,
  makeDesktopItem,
  makeWrapper,
  mxu-unwrapped,
  nssTools,
  stdenvNoCC,
}:

let
  pname = "maaend";
  version = "3.6.0-beta.5";

  src = fetchFromGitHub {
    owner = "MaaEnd";
    repo = "MaaEnd";
    tag = "v${version}";
    hash = "sha256-x0xOsuY/36f/aiOKnu7nVVN/z34F3LImedXJVcSJd3k=";
  };

  # agent/cpp-algo/MaaUtils submodule
  maaUtils = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaUtils";
    rev = "a069aac39078e4d0312bfcffc55060ddf384fd74";
    hash = "sha256-5qz8jUmJQLMMgaGNDKlRKj582rEqpazovOy/PWbxOXI=";
  };

  # assets/resource/model submodule
  maaendAI = fetchFromGitHub {
    owner = "MaaEnd";
    repo = "MaaEnd-AI";
    rev = "4360858b1ba876954cbbc76c3ca9b7295357cc35";
    hash = "sha256-0QsaFSwZbN/vX415IUQe3vb1FaG7zxzPZs8Oy2i+j+I=";
  };

  go-service = callPackage ./go-service.nix {
    inherit
      pname
      version
      src
      meta
      ;
  };

  cpp-algo = callPackage ./cpp-algo.nix {
    inherit
      pname
      version
      src
      maaUtils
      meta
      ;
  };

  runtimeTools = [
    nssTools
  ];

  meta = {
    description = "MAA Helper for Arknights: Endfield";
    homepage = "https://maaend.com";
    changelog = "https://github.com/MaaEnd/MaaEnd/releases/tag/v${version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "MaaEnd";
    platforms = lib.platforms.linux;
  };
in

stdenvNoCC.mkDerivation (finalAttrs: {
  inherit
    pname
    version
    src
    meta
    ;

  __structuredAttrs = true;
  strictDeps = true;

  passthru.updateScript = ./update.fish;

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
  ];

  postPatch = ''
    # write version to interface.json
    substituteInPlace assets/interface.json \
      --replace-fail '"version": "v0.1.0"' '"version": "v${finalAttrs.version}"'
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/{maafw,agent} $out/share/icons/hicolor/512x512/apps

    cp -rT ${maa-framework}/lib $out/lib/maafw
    cp -rT ${maa-framework}/share/MaaAgentBinary $out/lib/maafw/MaaAgentBinary

    makeWrapper ${mxu-unwrapped}/bin/mxu $out/bin/MaaEnd \
      --inherit-argv0 \
      --set MXU_PROJECT_DIR $out/lib \
      --prefix PATH : ${lib.makeBinPath runtimeTools}

    cp ${go-service}/bin/go-service $out/lib/agent/go-service
    cp ${cpp-algo}/agent/cpp-algo $out/lib/agent/cpp-algo
    cp -rT assets $out/lib

    # assets/resource/model submodule
    cp -rT ${maaendAI} $out/lib/resource/model

    cp README.md $out/lib/README.md
    cp LICENSE $out/lib/LICENSE
    cp $out/lib/locales/MaaEnd-Tiny.png $out/share/icons/hicolor/512x512/apps/MaaEnd-Tiny.png

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "maaend";
      type = "Application";
      desktopName = "MaaEnd";
      comment = "MAA Helper for Arknights: Endfield";
      icon = "MaaEnd-Tiny";
      startupWMClass = "MaaEnd";
      exec = "MaaEnd";
      categories = [ "Utility" ];
    })
  ];
})
