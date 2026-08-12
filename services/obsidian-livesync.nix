{ config, pkgs, ... }:

{
  networking.hostName = "obsidian-livesync";

  # CouchDB service configuration
  services.couchdb = {
    enable = true;
    bindAddress = "0.0.0.0";  # Only accessible via reverse proxy
    port = 5984;
    adminUser = "obsidian";
    adminPass = "REPLACE_WITH_A_SECRET_MANAGER_VALUE";
    package = pkgs.couchdb3;
  };

  systemd.services.couchdb-obsidian-init = {
    description = "Initialize CouchDB for Obsidian LiveSync";
    after = [ "couchdb.service" ];
    wants = [ "couchdb.service" ];
    wantedBy = [ "multi-user.target" ];
    
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      User = "root";
    };

    unitConfig = {
      ConditionPathExists = "!/var/lib/couchdb-obsidian-init.stamp";
    };

    script = let
      hostname = "http://127.0.0.1:5984";
      username = config.services.couchdb.adminUser;
      password = config.services.couchdb.adminPass;
      node = "_local";
    in ''
      until ${pkgs.curl}/bin/curl -sf ${hostname}/_up > /dev/null 2>&1; do
        echo "Waiting for CouchDB to start..."
        sleep 2
      done

      echo "Configuring CouchDB for Obsidian LiveSync..."

      ${pkgs.curl}/bin/curl -X POST "${hostname}/_cluster_setup" \
        -H "Content-Type: application/json" \
        -d '{"action":"enable_single_node","username":"${username}","password":"${password}","bind_address":"0.0.0.0","port":5984,"singlenode":true}' \
        --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/chttpd/require_valid_user" \
        -H "Content-Type: application/json" -d '"true"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/chttpd_auth/require_valid_user" \
        -H "Content-Type: application/json" -d '"true"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/httpd/WWW-Authenticate" \
        -H "Content-Type: application/json" -d '"Basic realm=\"couchdb\""' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/httpd/enable_cors" \
        -H "Content-Type: application/json" -d '"true"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/chttpd/enable_cors" \
        -H "Content-Type: application/json" -d '"true"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/chttpd/max_http_request_size" \
        -H "Content-Type: application/json" -d '"4294967296"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/couchdb/max_document_size" \
        -H "Content-Type: application/json" -d '"50000000"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/cors/credentials" \
        -H "Content-Type: application/json" -d '"true"' --user "${username}:${password}"

      ${pkgs.curl}/bin/curl -X PUT "${hostname}/_node/${node}/_config/cors/origins" \
        -H "Content-Type: application/json" -d '"app://obsidian.md,capacitor://localhost,http://localhost"' --user "${username}:${password}"

      touch /var/lib/couchdb-obsidian-init.stamp
      
      echo "CouchDB initialization complete!"
    '';
  };

}
