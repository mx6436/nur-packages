{
  cargo-tauri,
  fetchFromGitHub,
  fetchPnpmDeps,
  glib-networking,
  gtk3,
  lib,
  libayatana-appindicator,
  nodejs,
  openssl,
  pkg-config,
  pnpm_12,
  pnpmConfigHook,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook4,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "maa-log-analyzer";
  version = "3.13.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaLogAnalyzer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Roo+8EZBb1FAiyGYDnMwZxsIqbNTQ0Qfdo2wEn/Uuuc=";
  };

  cargoHash = "sha256-/cVw+oV4n78vJqcFqQunRtcv1rq+aOyttgQ08gmwV9w=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = "sha256-LGdfwk0qI0poWHrTxZwK7Tc0LRfcipSxmZ4+O4ScuXY=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail 'corepack pnpm@10.34.5' 'pnpm'
    # Tauri 注入 style nonce 会让 'unsafe-inline' 失效，导致 naive-ui 的运行时样式被 CSP 拦截
    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail 'corepack pnpm@10.34.5' 'pnpm' \
      --replace-fail '"security": {' '"security": {
      "dangerousDisableAssetCspModification": ["style-src"],'
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail 'libayatana-appindicator3.so.1' '${libayatana-appindicator}/lib/libayatana-appindicator3.so.1'
  '';

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    pkg-config
    pnpm_12
    pnpmConfigHook
    wrapGAppsHook4
  ];

  buildInputs = [
    glib-networking
    gtk3
    libayatana-appindicator
    openssl
    webkitgtk_4_1
  ];

  meta = {
    description = "Visual log analyzer for MaaFramework";
    homepage = "https://github.com/MaaXYZ/MaaLogAnalyzer";
    changelog = "https://github.com/MaaXYZ/MaaLogAnalyzer/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "maa-log-analyzer";
    platforms = lib.platforms.linux;
  };
})
