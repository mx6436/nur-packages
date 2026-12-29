{
  pname,
  version,
  src,
  maaUtils,
  meta,

  boost188,
  cmake,
  lib,
  ninja,
  maa-framework,
  onnxruntime,
  opencv,
  stdenv,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "${pname}-cpp-algo";
  inherit
    version
    src
    meta
    ;

  __structuredAttrs = true;
  strictDeps = true;

  cmakeDir = "../agent/cpp-algo";

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    boost188
    maa-framework
    onnxruntime
    opencv
    zlib
  ];

  # MaaUtils submodule
  prePatch = ''
    cp -rT ${maaUtils} agent/cpp-algo/MaaUtils
  '';

  postPatch = ''
    # Build against Nix-provided dependencies instead of MaaDeps.
    substituteInPlace agent/cpp-algo/MaaUtils/MaaUtils.cmake \
      --replace-fail 'include(''${MAADEPS_DIR}/maadeps.cmake)' "" \
      --replace-fail "find_package(fastdeploy_ppocr REQUIRED)" ""
    substituteInPlace agent/cpp-algo/MaaUtils/cmake/utils.cmake \
      --replace-fail 'detect_maadeps_triplet(MAADEPS_TRIPLET)' ""

    # gcc 不支持 -flto=thin。
    substituteInPlace agent/cpp-algo/MaaUtils/cmake/config.cmake \
      --replace-fail '-flto=thin' ""

    # Resolve framework paths from the packaged maa-framework output.
    substituteInPlace agent/cpp-algo/CMakeLists.txt \
      --replace-fail "RelWithDebInfo" "Release"

    # MaaUtils is provided by maa-framework, not this build tree.
    substituteInPlace agent/cpp-algo/source/CMakeLists.txt \
      --replace-fail "add_dependencies(icon-recognition-core MaaUtils)" "" \
      --replace-fail "add_dependencies(recogrid MaaUtils)" "" \
      --replace-fail "add_dependencies(cpp-algo MaaUtils)" ""
  '';

  cmakeFlags = [
    (lib.cmakeFeature "DEPS_DIR" "${maa-framework}")
    (lib.cmakeBool "BUILD_MAA_UTILS" false)
    (lib.cmakeBool "WITH_RPATH_LIBRARY" false)
    # OpenCV 4.14 弃用了 Mat_ 的逗号初始化，而 MaaEnd 官方依赖 OpenCV 4.12。
    # GCC 16 对 std::optional 误报 maybe-uninitialized。
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-Wno-error=deprecated-declarations -Wno-error=maybe-uninitialized")
  ];
})
