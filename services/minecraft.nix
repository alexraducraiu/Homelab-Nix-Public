{ config, pkgs, lib, ... }:

{
  networking.hostName = "minecraft";

  services.minecraft-server = {
    enable = true;
    eula = true;
    
    # 5GB allocation (leaving 1GB for OS)
    jvmOpts = "-Xms1G -Xmx5G -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M -XX:G1ReservePercent=20 -XX:InitiatingHeapOccupancyPercent=15 -XX:MaxTenuringThreshold=1 -XX:+PerfDisableSharedMem";    
    dataDir = "/var/lib/minecraft";
    declarative = true;
    openFirewall = true;
    
    serverProperties = {
      # Network
      server-port = 25565;
      server-ip = "";  # Bind to all interfaces
      online-mode = false;  # Allows cracked clients - no Mojang authentication
      enforce-secure-profile = false;  # Disables cryptographic profile verification (1.19+)
      
      # Server Identity
      motd = "Nix Server";
      
      # Player Limits
      max-players = 10;
      white-list = false;  # Set true if using whitelist above
      
      # Performance - Critical for 2-core system
      view-distance = 10;
      simulation-distance = 10;  # Entities/mobs update radius
      network-compression-threshold = 256;  # Compress packets >256 bytes
      
      # Gamemode & Difficulty
      gamemode = "survival";
      difficulty = "normal";
      hardcore = false;
      force-gamemode = false;  # Remember player's last mode
      
      # World Generation
      level-name = "world";
      level-seed = "";  # Random seed, or set specific seed
      level-type = "minecraft:normal";  # or "minecraft:flat", "minecraft:large_biomes", etc.
      generate-structures = true;  # Villages, temples, etc.
      max-world-size = 29999984;
      
      # Spawn Settings
      spawn-protection = 16;  # 33x33 area around spawn (0 to disable)
      spawn-animals = true;
      spawn-monsters = true;
      spawn-npcs = true;  # Villagers
      allow-nether = true;
      
      # PvP & Combat
      pvp = true;
      allow-flight = false;  # Set true if using flight mods
      
      # Administrative
      enable-command-block = false;  # Set true if using command blocks
      op-permission-level = 4;  # Full permissions for ops
      function-permission-level = 2;
      
      # Query & Status
      enable-status = true;  # Show as online in server list
      enable-query = false;
      
      enable-rcon = false;
      "rcon.port" = 25575;
      "rcon.password" = "";  # Set strong password if enabling RCON
      
      # Security & Moderation
      enforce-whitelist = false;  # Kick players not on whitelist after reload
      prevent-proxy-connections = false;
      player-idle-timeout = 0;  # Minutes before kicking idle players (0 = disabled)
      
      # Advanced
      max-tick-time = 60000;  # Watchdog timeout in ms (-1 to disable)
      max-chained-neighbor-updates = 1000000;
      entity-broadcast-range-percentage = 100;  # Render distance for entities
      sync-chunk-writes = true;  # Synchronous chunk saving
      use-native-transport = true;  # Linux optimization (epoll)
    };
    
  };
  
}
