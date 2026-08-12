{ config, pkgs, lib, ... }:

{
  networking.hostName = "firefly";

  # System user/group for Firefly
  users.groups.firefly = { };
  users.users.firefly = {
    isSystemUser = true;
    group = "firefly";
    home = "/var/lib/firefly-data";
    createHome = true;
  };

  # Writable paths for Laravel (main app + importer)
  systemd.tmpfiles.rules = [
    # Main Firefly
    "d /var/lib/firefly-data 0750 firefly firefly -"
    "d /var/lib/firefly-data/storage 0750 firefly firefly -"
    "d /var/lib/firefly-data/storage/logs 0750 firefly firefly -"
    "d /var/lib/firefly-data/storage/framework 0750 firefly firefly -"
    "d /var/lib/firefly-data/storage/framework/cache 0750 firefly firefly -"
    "d /var/lib/firefly-data/bootstrap 0750 firefly firefly -"
    "d /var/lib/firefly-data/bootstrap/cache 0750 firefly firefly -"

    # Data Importer
    "d /var/lib/firefly-importer 0750 firefly firefly -"
    "d /var/lib/firefly-importer/storage 0750 firefly firefly -"
    "d /var/lib/firefly-importer/storage/logs 0750 firefly firefly -"
    "d /var/lib/firefly-importer/storage/framework 0750 firefly firefly -"
    "d /var/lib/firefly-importer/storage/framework/cache 0750 firefly firefly -"
    "d /var/lib/firefly-importer/bootstrap 0750 firefly firefly -"
    "d /var/lib/firefly-importer/bootstrap/cache 0750 firefly firefly -"
  ];

  # PostgreSQL
  services.postgresql = {
    enable = true;
    ensureDatabases = [ "firefly" ];
    ensureUsers = [
      { name = "firefly"; ensureDBOwnership = true; }
    ];
  };

  # Firefly III (main app)
  services.firefly-iii = {
    enable = true;
    user = "firefly";
    group = "firefly";
    dataDir = "/var/lib/firefly-data";

    settings = {
      APP_ENV = "production";
      APP_URL = "http://10.42.0.185";

      APP_KEY_FILE = "/run/secrets/firefly-app-key";

      STORAGE_PATH = "/var/lib/firefly-data/storage";
      APP_BOOTSTRAP_CACHE = "/var/lib/firefly-data/bootstrap/cache";

      DB_CONNECTION = "pgsql";
      DB_HOST = "/run/postgresql";
      DB_DATABASE = "firefly";
      DB_USERNAME = "firefly";
      DB_PASSWORD_FILE = "/run/secrets/firefly-db-password";

      DB_SSL = false;
      TRUSTED_PROXIES = "*";
    };

    # Nginx + PHP-FPM wiring
    enableNginx = true;
    virtualHost = "10.42.0.185";

    poolConfig = {
      "pm" = "dynamic";
      "pm.max_children" = "16";
      "pm.start_servers" = "2";
      "pm.min_spare_servers" = "2";
      "pm.max_spare_servers" = "4";

      # Allow nginx to connect to the php-fpm socket
      "listen.owner" = "firefly";
      "listen.group" = "nginx";
      "listen.mode"  = "0660";
    };
  };

  # Firefly III Data Importer
  services.firefly-iii-data-importer = {
    enable = true;
    user = "firefly";
    group = "firefly";
    dataDir = "/var/lib/firefly-importer";

    settings = {
      APP_ENV = "production";

      FIREFLY_III_URL = "http://10.42.0.185";

      STORAGE_PATH = "/var/lib/firefly-importer/storage";
      APP_BOOTSTRAP_CACHE = "/var/lib/firefly-importer/bootstrap/cache";

      TRUSTED_PROXIES = "*";
    };

    enableNginx = true;
    virtualHost = "importer.firefly";

    poolConfig = {
      "pm" = "dynamic";
      "pm.max_children" = "8";
      "pm.start_servers" = "2";
      "pm.min_spare_servers" = "2";
      "pm.max_spare_servers" = "4";

      # Allow nginx to connect to the importer php-fpm socket
      "listen.owner" = "firefly";
      "listen.group" = "nginx";
      "listen.mode"  = "0660";
    };
  };

  # Keep nginx enabled so module vhosts are active
  services.nginx.enable = lib.mkDefault true;
}
