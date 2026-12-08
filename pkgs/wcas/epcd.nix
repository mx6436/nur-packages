{
  abix,
  cmake,
  fetchFromGitHub,
  lib,
  ninja,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "epcd";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "Sukanle";
    repo = "EPCD";
    rev = "524ce084953337d82c228f65eae3ea3dc3729311";
    hash = "sha256-lXsmekQF9M6SDTC3QY+iO3geLUuzBc7bOby4abIMGi0=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];

  propagatedBuildInputs = [
    abix
  ];

  cmakeFlags = [
    "-DEPCD_BUILD_TESTS=OFF"
  ];

  meta = {
    description = "SKL error/condition domain package";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
