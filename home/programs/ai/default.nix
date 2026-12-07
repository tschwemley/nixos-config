{ pkgs, ... }:
{
  imports = [
    ./ollama.nix
    ./pi-coding-agent.nix
  ];

  home.packages = with pkgs; [
    skills
  ];
}
