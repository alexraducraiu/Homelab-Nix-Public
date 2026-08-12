{ config, pkgs, lib, ... }:

{
  # Node Exporter - System metrics
  services.prometheus.exporters.node = {
    enable = true;
    port = 9100;
    
    enabledCollectors = [
      "systemd"      # Systemd unit states
      "processes"    # Process stats
    ];
    
    disabledCollectors = [
      "rapl"         # CPU power stats (not useful in VMs)
    ];
    
    openFirewall = true;
  };

  # Promtail - Log shipper to Loki
  services.promtail = {
    enable = true;
    
    configuration = {
      server = {
        http_listen_port = 9080;
        grpc_listen_port = 0;
      };
      
      # Send to main Grafana VM
      clients = [{
        url = "http://grafana:3100/loki/api/v1/push";
      }];
      
      scrape_configs = [
        # Systemd journal logs (main log source)
        {
          job_name = "journal";
          journal = {
            max_age = "12h";
            labels = {
              job = "systemd-journal";
              host = config.networking.hostName;
            };
          };
          relabel_configs = [
            {
              source_labels = [ "__journal__systemd_unit" ];
              target_label = "unit";
            }
            {
              source_labels = [ "__journal_priority" ];
              target_label = "priority";
            }
            {
              source_labels = [ "__journal__hostname" ];
              target_label = "hostname";
            }
          ];
        }
        
        # {
        #   job_name = "varlogs";
        #   static_configs = [{
        #     targets = [ "localhost" ];
        #     labels = {
        #       job = "varlogs";
        #       host = config.networking.hostName;
        #       __path__ = "/var/log/*.log";
        #     };
        #   }];
        #   pipeline_stages = [{
        #     regex = {
        #       expression = "^(?P<timestamp>\\S+\\s+\\S+)\\s+(?P<message>.*)$";
        #     };
        #   }];
        # }
      ];
    };
  };
}
