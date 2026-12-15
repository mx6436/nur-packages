{
  boost188,
  callPackage,
  cmake,
  cppzmq,
  dbus,
  fetchFromGitHub,
  lib,
  libei,
  libffi,
  libsodium,
  ninja,
  onnxruntime,
  opencv,
  pipewire,
  pkg-config,
  stdenv,
  systemd,
  wayland,
  zlib,
}:

let
  fastdeploy-ppocr = callPackage ./fastdeploy-ppocr.nix { };

  MaaUtils = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaUtils";
    rev = "a069aac39078e4d0312bfcffc55060ddf384fd74";
    hash = "sha256-5qz8jUmJQLMMgaGNDKlRKj582rEqpazovOy/PWbxOXI=";
  };

  IXWebSocket = fetchFromGitHub {
    owner = "machinezone";
    repo = "IXWebSocket";
    rev = "3d9c87b546f2eb9ac42f4f5d213ea0f191181fe7";
    hash = "sha256-+eEpIjoEPFejtyeo2q03AR8EmKCggP8I2hoWOLEJikA=";
  };

  # runtime agent binaries, installed to $out/share/MaaAgentBinary
  MaaAgentBinary = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaAgentBinary";
    rev = "173d43c4b5518064b27720b0cf08c781f291eba9";
    hash = "sha256-rj2ZropXC1BwNaMh9NfMxqBEKE5Tx8Eo/x677MglaqI=";
  };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "maa-framework";
  version = "6.1.0-rc.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MaaXYZ";
    repo = "MaaFramework";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-/2SzCwWIRscTff6rWXGTec8+zqzULFV4MBxO3BCEzj4=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    boost188
    cppzmq
    dbus
    fastdeploy-ppocr
    libei
    libffi
    libsodium
    onnxruntime
    opencv
    pipewire
    systemd
    wayland
    zlib
  ];

  passthru.updateScript = ./update.fish;

  postUnpack = ''
    cp -rT ${MaaUtils} "$sourceRoot/source/MaaUtils"
    cp -rT ${MaaAgentBinary} "$sourceRoot/3rdparty/MaaAgentBinary"
    cp -rT ${IXWebSocket} "$sourceRoot/3rdparty/IXWebSocket"
  '';

  postPatch = ''
    # remove the dependency on MaaDeps, which is replaced by the above buildInputs
    substituteInPlace CMakeLists.txt \
      --replace-fail 'maadeps_install(bin)' ""

    substituteInPlace source/MaaUtils/MaaUtils.cmake \
      --replace-fail 'include(''${MAADEPS_DIR}/maadeps.cmake)' ""

    substituteInPlace source/MaaUtils/cmake/utils.cmake \
      --replace-fail "detect_maadeps_triplet(MAADEPS_TRIPLET)" ""

    # Place .so files in $out/lib, not $out/bin
    while IFS= read -r f; do
      substituteInPlace "$f" --replace-fail "LIBRARY DESTINATION bin" "LIBRARY DESTINATION lib"
    done < <(grep -R -l --include='CMakeLists.txt' "LIBRARY DESTINATION bin" .)

    # disable thin LTO
    substituteInPlace source/MaaUtils/cmake/config.cmake \
      --replace-fail '-flto=thin' ""

    substituteInPlace source/MaaUtils/MaaUtils.cmake \
      --replace-fail \
      "OpenCV REQUIRED COMPONENTS core imgproc imgcodecs" \
      "OpenCV REQUIRED COMPONENTS core imgproc imgcodecs features2d calib3d flann"

    # gcc 16 在 -Wpedantic 下无法编译 PipeWire/SPA 头文件里的 GNU 复合字面量；
    # fastdeploy 的多态类没有虚析构函数，-Wdelete-non-virtual-dtor 会在 MaaFramework
    # 的 InferenceContext::make_shared 里被误报为 error
    substituteInPlace source/MaaUtils/cmake/config.cmake \
      --replace-fail \
      '"-Wall;-Werror;-Wextra;-Wpedantic;-Wno-missing-field-initializers"' \
      '"-Wall;-Werror;-Wextra;-Wno-missing-field-initializers;-Wno-error=delete-non-virtual-dtor"'
  '';

  cmakeFlags = [
    (lib.cmakeFeature "MAA_HASH_VERSION" finalAttrs.version)
    (lib.cmakeBool "WITH_RPATH_LIBRARY" false)
    (lib.cmakeBool "WITH_IOS_CONTROLLER" false) # build problem
  ];

  meta = {
    description = "Automation black-box testing framework based on image recognition";
    homepage = "https://maafw.com";
    changelog = "https://github.com/MaaXYZ/MaaFramework/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl3Only;
    platforms = lib.platforms.linux;
  };
})
