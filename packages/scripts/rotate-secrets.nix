{ writeScriptBin }:
writeScriptBin "rotate-secrets" /* sh */ ''
  find ./secrets/server \
    -type f \( -name "*.env" -o -name "*.yaml" -o -name "*.json" \) \
    -exec sops --in-place -r '{}' \;
''
