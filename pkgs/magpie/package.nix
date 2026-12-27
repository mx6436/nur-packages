{
  buildGoModule,
  bun,
  copyDesktopItems,
  fetchFromGitHub,
  glib-networking,
  gtk4,
  lib,
  libx11,
  makeDesktopItem,
  pkg-config,
  webkitgtk_6_0,
  wrapGAppsHook4,
  xdg-utils,
}:

let
  desktopItem = makeDesktopItem {
    name = "magpie";
    desktopName = "magpie";
    comment = "Local gateway that picks the model for each AI coding agent";
    exec = "magpie %u";
    icon = "magpie";
    categories = [
      "Development"
      "Utility"
    ];
    mimeTypes = [ "x-scheme-handler/magpie" ];
    startupWMClass = "magpie";
  };
in

buildGoModule (finalAttrs: {
  pname = "magpie";
  version = "0.1.7811";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "yetone";
    repo = "magpie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qvN9uitvlrIMN5SLCv3lEdTx0QL+aCPyqkW3sOqiGwM=";
  };

  vendorHash = "sha256-9nMvzt+liiFQgxFghrR4bMkYN5QGmD7DocZpRREA/TA=";

  subPackages = [ "." ];

  doCheck = false;

  tags = [
    "grpcnotrace"
    "production"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    copyDesktopItems
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    glib-networking
    gtk4
    libx11
    webkitgtk_6_0
  ];

  desktopItems = [ desktopItem ];

  postInstall = ''
    install -Dm644 internal/gui/icon-256.png $out/share/icons/hicolor/256x256/apps/magpie.png
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]}
      --set MAGPIE_BUN ${bun}/bin/bun
      --set MAGPIE_EXECUTABLE $out/bin/magpie
    )
  '';

  meta = {
    description = "Local gateway that picks the model for each AI coding agent";
    homepage = "https://usemagpie.ai";
    license = lib.licenses.mit;
    mainProgram = "magpie";
    platforms = lib.platforms.linux;
  };
})
