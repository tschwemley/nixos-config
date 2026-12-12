self:
let
  default =
    final: prev:
    let
      inherit (prev.stdenv.hostPlatform) system;

      # pkgsSmall = import self.inputs.nixpkgs-small {
      #   inherit system;
      #   inherit (prev.config) allowUnfree;
      # };
    in
    {
      inherit (self.packages.${system})
        anonymous-overflow
        azeron-software
        json2go
        nrepl
        redlib # TODO: remove once https://github.com/redlib-org/redlib/pull/603 is merged
        trmnl-server
        videoduplicatefinder
        wl-ocr
        ;

      inherit (self.inputs.niri.packages.${system}) niri;
      inherit (self.inputs.neovim-nightly-overlay.packages.${system}) tree-sitter;

      oidcproxy = self.inputs.oidcproxy.packages.${system}.default;

      # llama.cpp 1.1.0 in the pinned nixpkgs predates the `qwen4` tokenizer
      # pre-type, so it refuses to load Qwen4 GGUFs with
      # "unknown pre-tokenizer type: 'qwen4'". nixpkgs-small already has 1.1.1.
      # TODO: drop once the pinned nixpkgs is bumped past 1.1.1.
      # llama-cpp = pkgsSmall.llama-cpp;
      # llama-cpp-rocm = pkgsSmall.llama-cpp-rocm;
    };
in
{
  inherit default;

  # Custom defined overlays

  linux_zen_custom = import ./linux_zen_custom.nix;

  sops = import ./sops;
  vimPlugins = import ./vimplugins.nix self;
  yaziPlugins = import ./yaziplugins.nix self;
}
