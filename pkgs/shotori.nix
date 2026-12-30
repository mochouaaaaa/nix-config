{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  pkg-config,
  xz,
  fontconfig,
  freetype,
  libxcb,
  libxkbcommon,
  wayland,
  makeWrapper,
}:

let
  ortTarget = stdenv.hostPlatform.config;
  ortHashes = {
    x86_64-unknown-linux-gnu = "02aac0d3b4927026292088986d7a377c657c88761b1c068be217a67b35447678";
    aarch64-unknown-linux-gnu = "380c1b63eedf5671e7b39e4aa0f6c377ecc351c3a7b01ae708a707e73fb54709";
  };
  ortHash = ortHashes.${ortTarget};
  ortArchive = fetchurl {
    url = "https://cdn.pyke.io/0/pyke:ort-rs/ms@1.31.0/${ortTarget}.tar.lzma2";
    sha256 = ortHash;
  };
in
# iets build -E 'with import <nixpkgs> {}; callPackage ./pkgs/shotori.nix {}' --cores 8 --max-jobs 4 --impure
rustPlatform.buildRustPackage rec {
  pname = "shotori";
  version = "0.20.1";

  src = fetchFromGitHub {
    owner = "shotori-screenshot";
    repo = "shotori";
    rev = "v${version}";
    hash = "sha256-Iu3aeEAih/667y3xZUJeyWPSYb4opndH0a5vxKmdsSk=";
  };

  doCheck = false;

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
  };

  nativeBuildInputs = [
    pkg-config
    xz
    makeWrapper
  ];

  buildInputs = [
    fontconfig
    freetype
    libxcb
    libxkbcommon
    wayland
  ];

  # 上游 cargo build 默认只构建根 package，
  # 不需要构建 tools workspace 成员。
  cargoBuildFlags = [
    "-p"
    "shotori"
  ];

  preBuild = ''
    export ORT_CACHE_DIR="$TMPDIR/ort-cache"
    ort_dir="$ORT_CACHE_DIR/dfbin/${ortTarget}/${ortHash}"
    mkdir -p "$ort_dir"
    xz --decompress --stdout --format=raw --lzma2=dict=64MiB "${ortArchive}" | tar -x -C "$ort_dir"
  '';

  postInstall = ''
    DESTDIR="$out" sh scripts/install-desktop.sh ""
  '';

  postFixup = ''
    wrapProgram $out/bin/shotori \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          wayland
        ]
      }
  '';

  meta = {
    description = "Wayland-native screenshot tool with annotation and OCR";
    homepage = "https://github.com/shotori-screenshot/shotori";
    license = lib.licenses.mit;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "shotori";
  };
}
