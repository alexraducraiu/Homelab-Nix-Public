{ config, pkgs, lib, ... }:

{
  networking.hostName = "grafana";

  # Block stupid analytics
  networking.extraHosts = ''
    0.0.0.0 stats.grafana.org
  '';

  # Prometheus - Collects metrics from all VMs
  services.prometheus = {
    enable = true;
    port = 9090;
    
    retentionTime = "30d";
    globalConfig = {
      scrape_interval = "15s";
      evaluation_interval = "15s";
    };
    
    scrapeConfigs = [
      {
        job_name = "prometheus";
        static_configs = [{ targets = [ "localhost:9090" ]; }];
      }
      {
        job_name = "grafana";
        static_configs = [{ targets = [ "localhost:3000" ]; }];
      }
      {
        job_name = "grafana-node";
        static_configs = [{ targets = [ "localhost:9100" ]; }];
      }
      {
        job_name = "zoneminder";
        static_configs = [{ targets = [ "zoneminder:9100" ]; }];
      }
      {
        job_name = "jellyfin";
        static_configs = [{ targets = [ "jellyfin:9100" ]; }];
      }
      {
        job_name = "adguard";
        static_configs = [{ targets = [ "adguard:9100" ]; }];
      }
      {
        job_name = "traefik";
        static_configs = [{ targets = [ "traefik:9100" ]; }];
      }
      {
        job_name = "audiobookshelf";
        static_configs = [{ targets = [ "audiobookshelf:9100" ]; }];
      }
      {
        job_name = "filebrowser";
        static_configs = [{ targets = [ "filebrowser:9100" ]; }];
      }
      {
        job_name = "searxng";
        static_configs = [{ targets = [ "searxng:9100" ]; }];
      }
      {
        job_name = "tailscale";
        static_configs = [{ targets = [ "tailscale:9100" ]; }];
      }
      {
        job_name = "arr";
        static_configs = [{ targets = [ "arr:9100" ]; }];
      }
      {
        job_name = "llm";
        static_configs = [{ targets = [ "llm:9100" ]; }];
      }
    ];
  };

  # Loki - Collects logs from all VMs
  services.loki = {
    enable = true;
    
    configuration = {
      auth_enabled = false;

      analytics = {
        reporting_enabled = false;
      };

      server = {
        http_listen_port = 3100;
        grpc_listen_port = 9096;
      };
      
      common = {
        path_prefix = "/var/lib/loki";
        storage = {
          filesystem = {
            chunks_directory = "/var/lib/loki/chunks";
            rules_directory = "/var/lib/loki/rules";
          };
        };
        replication_factor = 1;
        ring = {
          instance_addr = "127.0.0.1";
          kvstore.store = "inmemory";
        };
      };
      
      schema_config = {
        configs = [{
          from = "2024-01-01";
          store = "tsdb";
          object_store = "filesystem";
          schema = "v13";
          index = {
            prefix = "index_";
            period = "24h";
          };
        }];
      };
      
      compactor = {
        working_directory = "/var/lib/loki/compactor";
        compaction_interval = "10m";
        retention_enabled = true;
        retention_delete_delay = "2h";
        retention_delete_worker_count = 150;
        delete_request_store = "filesystem";
      };
      
      limits_config = {
        retention_period = "744h";  # 31 days
        reject_old_samples = true;
        reject_old_samples_max_age = "168h";
      };
    };
  };

  # Tempo - Distributed tracing
  services.tempo = {
    enable = true;
    
    settings = {
      server.http_listen_port = 3200;
      
      distributor.receivers = {
        jaeger.protocols = {
          thrift_http.endpoint = "0.0.0.0:14268";
          grpc.endpoint = "0.0.0.0:14250";
        };
        otlp.protocols = {
          http.endpoint = "0.0.0.0:4318";
          grpc.endpoint = "0.0.0.0:4317";
        };
      };
      
      ingester = {
        trace_idle_period = "10s";
        max_block_bytes = 1048576;
        max_block_duration = "5m";
      };
      
      compactor.compaction = {
        compaction_window = "1h";
        max_compaction_objects = 1000000;
        block_retention = "240h";
      };
      
      storage.trace = {
        backend = "local";
        wal.path = "/var/lib/tempo/wal";
        local.path = "/var/lib/tempo/blocks";
      };
    };
  };

  # Grafana - Main dashboard
  services.grafana = {
    enable = true;
    
    settings = {
      server = {
        http_addr = "0.0.0.0";
        http_port = 3000;
        root_url = "http://grafana:3000/";
      };
      
      security = {
        admin_user = "admin";
      };
      
      users = {
        allow_sign_up = false;
        default_theme = "dark";
      };
      
      analytics = {
        reporting_enabled = false;
        check_for_updates = false;
      };
    };
    
    provision = {
      enable = true;
      datasources.settings.datasources = [
        {
          name = "Prometheus";
          type = "prometheus";
          url = "http://localhost:9090";
          isDefault = true;
          jsonData.timeInterval = "15s";
        }
        {
          name = "Loki";
          type = "loki";
          url = "http://localhost:3100";
        }
        {
          name = "Tempo";
          type = "tempo";
          url = "http://localhost:3200";
        }
      ];
    };
  };

  systemd.services.grafana.environment.GF_SECURITY_ADMIN_PASSWORD__FILE =
    "/run/secrets/grafana-admin-password";

  networking.firewall.allowedTCPPorts = [
    3000   # Grafana
    9090   # Prometheus
    9100   # Node exporter
    3100   # Loki
    3200   # Tempo
    4317   # OTLP gRPC
    4318   # OTLP HTTP
    9096   # Loki gRPC
    14250  # Jaeger gRPC
    14268  # Jaeger HTTP
  ];
  
  systemd.tmpfiles.rules = [
    "d /var/lib/prometheus 0755 prometheus prometheus -"
    "d /var/lib/grafana 0755 grafana grafana -"
    "d /var/lib/loki 0755 loki loki -"
    "d /var/lib/loki/chunks 0755 loki loki -"
    "d /var/lib/loki/rules 0755 loki loki -"
    "d /var/lib/loki/compactor 0755 loki loki -"
    "d /var/lib/tempo 0755 tempo tempo -"
    "d /var/lib/tempo/wal 0755 tempo tempo -"
    "d /var/lib/tempo/blocks 0755 tempo tempo -"
  ];
}
