{
  stdenvNoCC,
  qmk,
  callPackage,
  zapp,
  name,
  version,
  source,
  keyboard,
  keymap,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${name}-firmware";
  inherit version;

  dontUnpack = true;
  dontFixup = true;
  strictDeps = true;
  nativeBuildInputs = [ qmk ];

  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR

    keymapDir=userspace/keyboards/${keyboard}/keymaps/${name}
    mkdir -p "$keymapDir"
    cp ${finalAttrs.passthru.keymap}/* "$keymapDir"/
    echo '{"userspace_version": "1.0", "build_targets": []}' > userspace/qmk.json

    QMK_HOME=${source} QMK_USERSPACE=$PWD/userspace \
      qmk compile -j "$NIX_BUILD_CORES" -kb ${keyboard} -km ${name} \
        -e BUILD_DIR=$PWD/build -e SKIP_GIT=true -e COPY=true
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir $out
    find build -maxdepth 1 -type f \( -name '*.bin' -o -name '*.hex' -o -name '*.uf2' \) -exec cp {} $out/ \;
    [ -n "$(ls $out)" ] || { echo "qmk produced no firmware file" >&2; exit 1; }
    runHook postInstall
  '';

  passthru = {
    inherit keymap;
    flash = callPackage ./flash.nix {
      inherit name zapp;
      firmware = finalAttrs.finalPackage;
    };
  };
})
