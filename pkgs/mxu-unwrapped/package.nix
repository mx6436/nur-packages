{
  lib,
  fetchFromGitHub,
  fetchPnpmDeps,

  cargo-tauri,
  nix-update-script,
  nodejs,
  pnpm_12,
  pnpmConfigHook,
  pkg-config,
  rustPlatform,
  wrapGAppsHook3,

  aws-lc,
  android-tools,
  glib-networking,
  gst_all_1,
  libayatana-appindicator,
  openssl,
  webkitgtk_4_1,
}:

let
  pnpm = pnpm_12;
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mxu-unwrapped";
  version = "2.14.0-beta.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MXU";
    tag = "v${finalAttrs.version}";
    hash = "sha256-a+8LRY7KxObhvfGOA3yDA120rWYHoCS1pLmXqf8pCDE=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    inherit pnpm;
    hash = "sha256-viicjbQj1AEpvR4FOBFsKPUKlcV/2/3B3/9xLnuW7Uk=";
  };

  cargoHash = "sha256-5YRB0MNNlirvESdVcTBg1co0Fm8K/ifDz+N++TRFeKs=";
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  buildFeatures = [
    "xdg-data-dir"
  ];

  env.CARGO_PROFILE_RELEASE_DEBUG = "false";

  patches = [
    ./disable-auto-update.patch
    ./project-dir-env.patch
  ];

  postPatch = ''
    substituteInPlace src-tauri/tauri.conf.json --replace-fail \
      "0.1.0" "${finalAttrs.version}"

    substituteInPlace src-tauri/Cargo.toml --replace-fail \
      "0.1.0" "${finalAttrs.version}"
  '';

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    pkg-config
    pnpm
    pnpmConfigHook
    wrapGAppsHook3
  ];

  buildInputs = [
    aws-lc
    glib-networking
    gst_all_1.gst-plugins-good
    libayatana-appindicator
    openssl
    webkitgtk_4_1
  ];

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --prefix PATH : ${lib.makeBinPath [ android-tools ]}
    )
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=unstable" ];
  };

  meta = {
    description = "MaaFramework Next UI";
    homepage = "https://github.com/MistEO/MXU";
    changelog = "https://github.com/MistEO/MXU/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "mxu";
    platforms = lib.platforms.linux;
  };
})
