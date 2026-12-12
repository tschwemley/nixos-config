{
  services = {
    postgresql = {
      enable = true;
      enableTCPIP = true;
      extensions = ps: with ps; [ pgvector ];

      authentication = ''
        # TYPE  DATABASE        USER            ADDRESS                 METHOD
        # Allow the system user 'postgres' to connect locally without a password
        local   all             postgres                                peer

        # Require a password for all other local connections
        local   all             all                                     scram-sha-256

        # Remote rules
        host    keycloak        keycloak        127.0.0.1/32            scram-sha-256
        host    all             all             100.64.0.0/10           scram-sha-256
      '';

      identMap = ''
        # mapName systemUser  DBUser
        user_map  root        postgres
        user_map  postgres    postgres

        # Let other names login as themselves
        user_map  /^(.*)$     \1
      '';
    };

    prometheus.exporters.postgres = {
      enable = true;
      listenAddress = "127.0.0.1";
      port = 9187; # TODO: port-map?
    };
  };

  systemd.services.postgresql.stopIfChanged = false;
}
