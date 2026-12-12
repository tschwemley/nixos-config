{ self, config, ... }: {
  programs.pi-coding-agent = {
    enable = true;

    configDir = "${config.xdg.configHome}/pi/agent";

    models = {
      providers = {
        llama-cpp = {
          api = "openai-completions";
          # llama-server has no auth; the key just has to be non-empty.
          apiKey = "none";
          baseUrl = "http://127.0.0.1:4141/v1";
          models = [
            {
              # Matches services.llama-cpp.settings.alias in
              # nixos/services/llama-cpp.nix
              id = "qwen4-35b-a3b";
            }
          ];
        };

      };
    };

    settings = {
      defaultModel = "qwen4-35b-a3b";
      defaultProvider = "llama-cpp";
    };
  };

  sops.secrets.pi_openrouter_api_key = {
    key = "pi_openrouter_api_key";
    mode = "0400";
    sopsFile = "${self.lib.secrets.home}/pi-coding-agent.yaml";
  };

  sops.secrets.pi_openrouter_auth = {
    key = "";
    format = "json";
    mode = "0600";
    path = "${config.xdg.configHome}/pi/agent/auth.json";
    sopsFile = "${self.lib.secrets.home}/pi-coding-agent-auth.json";
  };

  # xdg.configFile.openrouter = {
  #   type = "api_key";
  #   key = "!sops -d --extract '[\"pi_openrouter_api_key\"]' ${self.lib.secret "home" "pi-coding-agent.yaml"}";
  # };
}
