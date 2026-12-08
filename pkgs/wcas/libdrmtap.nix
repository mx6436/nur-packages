{
  fetchFromGitHub,
  lib,
  libcap,
  libdrm,
  libGL,
  libseccomp,
  libva,
  meson,
  ninja,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "libdrmtap";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "fxd0h";
    repo = "libdrmtap";
    tag = "v0.5.5";
    hash = "sha256-MGlsmnol5vBIOvrbZOX1V/VRjPY3ZwsYdzO09V18EDQ=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libcap
    libdrm
    libGL
    libseccomp
    libva
  ];

  mesonBuildType = "release";

  mesonFlags = [
    "-Dhelper=enabled"
    "-Degl=enabled"
  ];

  # Upstream has no Meson option for its test and example programs, and none of
  # them is installed, so drop the section of meson.build that declares them.
  postPatch = ''
    grep -q '^# Tests$' meson.build
    sed -i '/^# Tests$/,$d' meson.build
  '';

  meta = {
    description = "DRM screen capture library with GPU detiling and a confined capture helper";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
