{
  boost188,
  cmake,
  fetchFromGitHub,
  lib,
  maa-framework,
  opencv,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "maa-mitm";
  version = "0.1.0";

  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Sukanle";
    repo = "MaaMITM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-258W/djL+o/ANmxjaxmGwa9d8Xg5q3BcgmLpP0CI8D4=";
  };

  nativeBuildInputs = [ cmake ];

  # maa-framework's CMake config requires these to be found at configure time
  buildInputs = [
    boost188
    maa-framework
    opencv
  ];

  cmakeFlags = [ (lib.cmakeBool "MAAMITM_BUILD_WCAS_CLI" false) ];

  meta = {
    description = "Third-party MaaFramework custom controllers";
    homepage = "https://github.com/Sukanle/MaaMITM";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
