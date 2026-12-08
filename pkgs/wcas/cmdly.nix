{
  cmake,
  fetchFromGitHub,
  fmt,
  lib,
  ninja,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "cmdly";
  version = "1.0";

  src = fetchFromGitHub {
    owner = "Sukanle";
    repo = "cmdly";
    rev = "9eb0fb1bf4036d302386fd10517c44f90340d305";
    hash = "sha256-hEERjZsaG2zT5yAu2HJxpqNP1WJekKcsB3+zmFo7QJY=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    fmt
  ];

  # Upstream installs its CMake export to an unversioned <prefix>/export with
  # CMake's package name (CmdlyConfig.cmake), which find_package(cmdly) misses.
  postInstall = ''
    mkdir -p $out/lib/cmake/cmdly
    cat > $out/lib/cmake/cmdly/cmdly-config.cmake <<'EOF'
    include(CMakeFindDependencyMacro)
    find_dependency(fmt CONFIG)
    include("''${CMAKE_CURRENT_LIST_DIR}/../../../export/CmdlyConfig.cmake")
    EOF
  '';

  meta = {
    description = "Line editor used by the wcasrun launcher";
    license = with lib.licenses; [
      asl20
      bsd3
    ];
    platforms = lib.platforms.unix;
  };
}
