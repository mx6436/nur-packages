{
  lib,
  fetchFromGitHub,
  fetchPnpmDeps,

  cargo-tauri,
  nodejs,
  pnpm_12,
  pnpmConfigHook,
  pkg-config,
  rustPlatform,

  aws-lc,
  android-tools,
  glib-networking,
  libayatana-appindicator,
  openssl,
  webkitgtk_4_1,
  wrapGAppsHook3,
}:

let
  pnpm = pnpm_12;
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mxu-unwrapped";
  version = "2.13.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MXU";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EoDEwG9wQg1mCWSHA85XK2Gd7M4vgcRpympOuCGs7AA=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    inherit pnpm;
    hash = "sha256-viicjbQj1AEpvR4FOBFsKPUKlcV/2/3B3/9xLnuW7Uk=";
  };

  cargoHash = "sha256-/rXkhOBzhvHpv5lfSPxchxHm/1aCZgN9/kYfsETxKOM=";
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

  meta = {
    description = "MaaFramework Next UI";
    homepage = "https://github.com/MistEO/MXU";
    changelog = "https://github.com/MistEO/MXU/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "mxu";
    platforms = lib.platforms.linux;
  };
})
