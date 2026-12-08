{
  cmake,
  fetchFromGitHub,
  lib,
  ninja,
  stdenv,
}:

let
  # ABIX's MICS -> HLMD submodules use SSH URLs, which fetchFromGitHub cannot
  # clone, so they are fetched separately at the revisions v0.6.0 pins.
  MICS = fetchFromGitHub {
    owner = "Sukanle";
    repo = "MICS";
    rev = "6d2827f795d1606e27eac185caa3696746feebd1";
    hash = "sha256-Fn/0XQnI1jUppR16FjfI1aQVBK+B3Ur5tWCQhogS4jg=";
  };

  HLMD = fetchFromGitHub {
    owner = "Sukanle";
    repo = "HLMD";
    rev = "5f6f047d999dbe607a79fbff9dbc66b9fed6a897";
    hash = "sha256-0Bw0LBCXkyy33dapLjYkE4/5lEQoeSomwycrfXsdoSo=";
  };
in

stdenv.mkDerivation {
  pname = "abix";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "Sukanle";
    repo = "ABIX";
    tag = "v0.6.0";
    hash = "sha256-YVZr8Ng8uDUK0PDwsbpMPsnKV1JEufhw1aysD5V+4hQ=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];

  postUnpack = ''
    cp -rT --no-preserve=mode ${MICS} "$sourceRoot/MICS"
    cp -rT --no-preserve=mode ${HLMD} "$sourceRoot/MICS/HLMD"
  '';

  cmakeFlags = [
    "-DABIX_BUILD_RUNTIME_ONLY=ON"
  ];

  meta = {
    description = "SKL ABIX cross-DLL runtime with the bundled MICS and HLMD headers";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
