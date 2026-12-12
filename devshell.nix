pkgs:
let
  scripts = import ./packages/scripts pkgs;
in
{
  default = pkgs.mkShell {
    packages = with pkgs; [
      # nix
      compose2nix
      direnv
      disko
      git
      home-manager
      nixfmt
      nix-output-monitor
      nix-tree
      nix-update
      nurl
      sops

      # scripts
      scripts.buildHost
      scripts.nix-update-all
      scripts.rotateSecrets

      # TODO: Testing... remove if not keeping (01/20/26)
      deadnix
      nvd
      statix
    ];
  };
}
