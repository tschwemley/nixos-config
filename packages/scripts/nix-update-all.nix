{ writeScriptBin }:
writeScriptBin "nix-update-all" /* sh */ ''
  # list paths using nix-update, remove default.nix files, and replace '/' with '.' to convert to attributes
  packages=$(rg -li nix-update packages --iglob '!*default.nix' --sort path \
      | sed 's|^packages/||; s|\.nix$||; s|/|.|g')
  for package in $packages
  do 
    echo $package
    nix-update "$package" --flake
  done
''
