{
  lib,
  stdenv,
  rustPlatform,
  pkg-config,
  libusb1,
  cacert,
  versionCheckHook,
  src,
}:
rustPlatform.buildRustPackage {
  pname = "zapp";
  inherit ((lib.importTOML "${src}/zapp/Cargo.toml").package) version;
  inherit src;
  cargoLock.lockFile = "${src}/Cargo.lock";

  strictDeps = true;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libusb1 ];

  nativeCheckInputs = [ cacert ];
  preCheck = ''
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 udev/50-zsa.rules $out/lib/udev/rules.d/50-zsa.rules
  '';

  meta = {
    description = "CLI tool for flashing ZSA keyboards";
    homepage = "https://github.com/zsa/zapp";
    license = lib.licenses.mit;
    mainProgram = "zapp";
  };
}
