{ pkgs, ... }:
{
  imports = [
    ./pi-coding-agent.nix
  ];

  home.packages = with pkgs; [
    skills
  ];
}
