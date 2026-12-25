{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  buildGoModule,
  makeWrapper,
  nodejs,
  pnpm_12,
  pnpmConfigHook,
  maa-framework,
}:

let
  pname = "maa-debugger";
  # rft/nodejs is a rewrite branch without releases of its own, so the version
  # is the latest tag reachable from the branch plus the commit date.
  version = "1.19.2-unstable-2026-12-24";

  pnpm = pnpm_12;

  src = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaDebugger";
    rev = "2d872fbd11aeda2caa9f7d9ca7e406b0b7b47b30";
    hash = "sha256-QyCqMClvrU8z0EDSLE+218bU7vmlx1puxBlDmiFTIkM=";
  };

  vendorHash = "sha256-QUy/2giVugh70i+ERabwkVMOFRNUNoiP+378EfT0qi4=";

  frontend = stdenvNoCC.mkDerivation {
    pname = "${pname}-frontend";
    inherit version src;

    __structuredAttrs = true;

    pnpmDeps = fetchPnpmDeps {
      inherit pname version src;
      fetcherVersion = 4;
      inherit pnpm;
      hash = "sha256-uYtQC142M8+zp6BCfwX/uIqfLqdGK5TnaeYArMBxtqs=";
      sourceRoot = "${src.name}/web";
    };

    pnpmRoot = "web";

    nativeBuildInputs = [
      nodejs
      pnpm
      pnpmConfigHook
    ];

    buildPhase = ''
      (cd web && pnpm run build)
    '';

    installPhase = ''
      mkdir -p $out
      mv web/dist $out/dist
    '';
  };
in

buildGoModule (finalAttrs: {
  inherit
    pname
    version
    src
    vendorHash
    ;

  __structuredAttrs = true;

  modRoot = "server";
  subPackages = [ "cmd/server" ];

  ldflags = [
    "-X github.com/MaaXYZ/MaaDebugger/internal/buildinfo.Version=${version}"
    "-X github.com/MaaXYZ/MaaDebugger/internal/buildinfo.CommitSHA=${src.rev}"
  ];

  nativeBuildInputs = [
    makeWrapper
  ];

  preConfigure = ''
    mkdir -p server/frontend/dist
    cp -r ${frontend}/dist/* server/frontend/dist/
  '';

  postInstall = ''
    mv $out/bin/server $out/bin/MaaDebugger

    mkdir -p $out/lib/maafw
    ln -s ${maa-framework}/lib/* $out/lib/maafw
    ln -s ${maa-framework}/share/MaaAgentBinary $out/lib/maafw/MaaAgentBinary

    wrapProgram $out/bin/MaaDebugger \
      --set-default MAAFW_BINARY_PATH $out/lib/maafw
  '';

  passthru = {
    # Exposed so nix-update can refresh the frontend dependency hash.
    inherit (frontend) pnpmDeps;
    updateScript = ./update.fish;
  };

  meta = {
    description = "Official desktop debugger for MaaFramework, featuring a web-based UI and real-time task inspection.";
    homepage = "https://github.com/MaaXYZ/MaaDebugger/tree/rft/nodejs";
    license = lib.licenses.mit;
    mainProgram = "MaaDebugger";
    platforms = lib.platforms.linux;
  };
})
