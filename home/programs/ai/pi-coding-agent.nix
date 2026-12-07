{ self, config, ... }: {
  programs.pi-coding-agent = {
    enable = true;

    configDir = "${config.xdg.configHome}/pi/agent";

    models = {
      providers = {
        ollama = {
          api = "openai-completions";
          apiKey = "ollama";
          baseUrl = "http://localhost:11434/v1";
          models = [
            {
              id = "llama3.1:8b";
            }
          ];
        };

      };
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
