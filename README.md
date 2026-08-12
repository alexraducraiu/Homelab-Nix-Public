# Homelab

My NixOS configuration for the homelab.

The setup is split into small VM/LXC configs, with shared defaults in `modules/` and service configs in `services/`. It includes reverse proxies, DNS, Tailscale, storage mounts, monitoring, and a few self-hosted apps.

`flake.nix` contains the available NixOS configurations. For example:

```sh
nixos-rebuild build --flake .#traefik-vm
```

This is the public version of the config. Domains, IPs, hardware details, and secrets have been replaced with placeholders.
