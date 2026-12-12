{
  config,
  pkgs,
  ...
}:
{
  # dependencies required by plugins
  home.packages = with pkgs; [
    poppler-utils # for pdf preview
    rich-cli
  ];

  programs.yazi = {
    enable = true;
    enableZshIntegration = config.programs.zsh.enable;

    initLua = ./init.lua;

    shellWrapperName = "y"; # old option was "yy"

    keymap = import ./keymap.nix;
    plugins = import ./plugins.nix pkgs.yaziPlugins;
    settings = import ./settings.nix;
  };
}
