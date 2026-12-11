{
  writeShellApplication,
  zapp,
  name,
  firmware,
}:
writeShellApplication {
  name = "flash-${name}";
  runtimeInputs = [ zapp ];
  text = ''
    shopt -s nullglob
    files=(${firmware}/*.bin ${firmware}/*.hex)
    exec zapp flash "''${files[0]}" "$@"
  '';
  meta.description = "Flash the ${name} firmware";
}
