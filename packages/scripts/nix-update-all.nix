{
  writeScriptBin,
  zsh,
}:
writeScriptBin "nix-update-all" /* zsh */ ''
  #!${zsh}/bin/zsh
  packages=$(rg -li nix-update ${./..} | rg '.*packages/(.*)\.nix' -r '$1' | sort)
  for package in $packages
  do 
    echo $package
    # nix-update --flake "$package" --version branch
  done
''
