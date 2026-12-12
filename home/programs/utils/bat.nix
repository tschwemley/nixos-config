{ pkgs, ... }:
let
  bat-help = pkgs.writeShellScriptBin "bh" "$@ --help | bat -pl man";
in
{
  home = {
    packages = [ bat-help ];
    shellAliases.batf = "tail -f | bat -pl";
  };

  programs.bat = {
    enable = true;
    syntaxes = {
      kdl = {
        src = pkgs.fetchFromGitHub {
          owner = "eugenesvk";
          repo = "sublime-KDL";
          rev = "e98f4c331bb6164e5d10d36cf1ca0f4a5068b9c9";
          hash = "sha256-y08lk8PbnFOvBWRCrMF6WKwOxD0BNPn6XfgXKFRUCeI=";
        };

        file = "KDL1.sublime-syntax";
      };
    };
  };
}
