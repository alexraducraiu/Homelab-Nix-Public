{ config, pkgs, lib, ... }:

{
  networking.hostName = "searxng";

  users.users.searxng = {
    isSystemUser = true;
    group = "searxng";
    home = "/var/lib/searxng";
    createHome = true;
  };

  users.groups.searxng = {};

  environment.systemPackages = with pkgs; [
    searxng
    redis
  ];

  environment.etc."searxng/settings.yml".text = ''
    use_default_settings: true

    general:
      debug: false
      instance_name: "SearXNG"

    search:
      safe_search: 0
      autocomplete: 'google'
      default_lang: "all"
      formats:
        - html
      favicon_resolver: "google"

    server:
      limiter: false
      image_proxy: true
      port: 8888
      bind_address: 0.0.0.0
      base_url: https://search.example.com/

    redis:
      url: redis://localhost:6379/0

    engines:
      - name: wikidata
        disabled: true

      - name: wikipedia
        disabled: true

      - name: qwant
        disabled: true

      - name: startpage
        disabled: true

      - name: reddit
        engine: reddit
        shortcut: re
        page_size: 25
        disabled: false
  '';

  environment.etc."searxng/favicons.toml".text = ''
    [favicons]

    cfg_schema = 1   # config's schema version no.

    [favicons.cache]

    db_url = "/var/cache/searxng/faviconcache.db"
    LIMIT_TOTAL_BYTES = 2147483648
  '';

  systemd.tmpfiles.rules = [
    "d /var/cache/searxng 0755 searxng searxng -"
  ];

  systemd.services.searxng = {
    description = "SearXNG metasearch engine";
    after = [ "network-online.target" "redis.service" ];
    wants = [ "network-online.target" "redis.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.searxng}/bin/searxng-run -c /etc/searxng/settings.yml";
      Restart = "always";
      User = "searxng";
      WorkingDirectory = "/var/lib/searxng";
      EnvironmentFile = "/run/secrets/searxng.env";
    };
  };

  services.redis.servers."" = {
    enable = true;
    bind = "127.0.0.1";
    port = 6379;
  };

}
