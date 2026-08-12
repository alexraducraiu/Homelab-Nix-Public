{ config, pkgs, ... }:

{
  networking.hostName = "zabbix";

  # Firewall
  networking.firewall.allowedTCPPorts = [
    8080   # Zabbix web UI
  ];

  # PostgreSQL
  services.postgresql = {
    enable = true;
    ensureDatabases = [ "zabbix" ];
    ensureUsers = [
      {
        name = "zabbix";
        ensureDBOwnership = true;
      }
    ];
  };

  # Zabbix server
  services.zabbixServer = {
    enable = true;
    openFirewall = true;
    database = {
      type = "pgsql";
      name = "zabbix";
      user = "zabbix";
      socket = "/run/postgresql";
      createLocally = true;
    };

    settings = {
      ListenPort = 10051;
      CacheSize = "256M";
      HistoryCacheSize = "64M";
      TrendCacheSize = "64M";
      ValueCacheSize = "64M";

      Timeout = 10;
      StartPollers = 5;
      StartTrappers = 5;
      StartPingers = 1;
      StartDiscoverers = 1;
    };
  };

  # Zabbix web UI
  services.zabbixWeb = {
    enable = true;
    frontend = "nginx";
  
    server = {
      address = "zabbix";
      port = 10051;
    };
  
    database = {
      type = "pgsql";
      name = "zabbix";
      user = "zabbix";
      socket = "/run/postgresql";
    };
  
    nginx.virtualHost = {
      serverName = "zabbix";
      listen = [
        {
          addr = "0.0.0.0";
          port = 8080;
        }
      ];
    };
  };
  
  services.phpfpm.pools.zabbix.phpPackage = pkgs.php83; # fixes php depracation error
}
