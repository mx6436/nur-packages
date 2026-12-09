{
  boost192,
  callPackage,
  cmake,
  fetchFromGitHub,
  fmt,
  lib,
  libdrm,
  libgbm,
  libGL,
  liburing,
  libx11,
  libxau,
  libxcb,
  libxdmcp,
  libxext,
  libxi,
  libxkbcommon,
  libxtst,
  meson,
  ninja,
  opencv4,
  pcre2,
  pkg-config,
  python3,
  stdenv,
  tomlplusplus,
  vulkan-loader,
  wayland,
  wayland-protocols,
  wayland-scanner,
  xwayland,
}:

let
  abix = callPackage ./abix.nix { };
  cmdly = callPackage ./cmdly.nix { };
  epcd = callPackage ./epcd.nix { inherit abix; };
  libdrmtap = callPackage ./libdrmtap.nix { };
in

stdenv.mkDerivation {
  pname = "wcas";
  version = "0-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "Sukanle";
    repo = "WCAS";
    rev = "afbbc830c97fe75ee7a11ce0cc0158ebcc1ceca9";
    hash = "sha256-pZb3/oDmNEb/yuHMFZcgn2h2gObFgTwa71NpwIH9rR4=";
  };

  nativeBuildInputs = [
    cmake
    meson
    ninja
    pkg-config
    python3
    wayland-protocols
    wayland-scanner
  ];

  buildInputs = [
    boost192
    cmdly
    fmt
    libdrm
    libgbm
    libGL
    liburing
    libx11
    libxau
    libxcb
    libxdmcp
    libxext
    libxi
    libxkbcommon
    libxtst
    opencv4
    pcre2
    tomlplusplus
    vulkan-loader
    wayland
  ];

  propagatedBuildInputs = [
    abix
    epcd
    libdrmtap
  ];

  cmakeFlags = [
    "-DWAYLAND_CORE_XML=${wayland-scanner}/share/wayland/wayland.xml"
    "-DWAYLAND_PROTOCOLS_DIR=${wayland-protocols}/share/wayland-protocols"
    "-DWCAS_BUILD_TESTS=OFF"
    "-DWCAS_BUILD_TEST_DEMOS=OFF"
  ];

  # Upstream gives wcasrun neither an install rule nor an install rpath; mirror
  # what wcasctl already gets instead of copying the binary out of the build tree.
  postPatch = ''
    substituteInPlace tools/CMakeLists.txt \
      --replace-fail 'set_target_properties(wcasctl PROPERTIES INSTALL_RPATH' \
      'set_target_properties(wcasctl wcasrun PROPERTIES INSTALL_RPATH'
    substituteInPlace tools/CMakeLists.txt \
      --replace-fail 'install(TARGETS wcasctl RUNTIME DESTINATION' \
      'install(TARGETS wcasctl wcasrun RUNTIME DESTINATION'

    # XwaylandBridge probes hardcoded FHS paths; point it at the Nix store copy
    substituteInPlace src/SKL/WCAS/Private/Compositor/Linux/XWayland.cpp \
      --replace-fail '::access("/usr/bin/Xwayland", X_OK) != 0 && ::access("/usr/local/bin/Xwayland", X_OK) != 0' \
      '::access("${xwayland}/bin/Xwayland", X_OK) != 0' \
      --replace-fail '::execlp("Xwayland", "Xwayland"' \
      '::execlp("${xwayland}/bin/Xwayland", "Xwayland"'
  '';

  meta = {
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
