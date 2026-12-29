{ pkgs, ... }:

{
  # Rootless container runtime for local development.
  virtualisation.podman = {
    enable = true;
    extraPackages = [ pkgs.podman-compose ];
  };
  virtualisation.containers.registries.settings = {
    "unqualified-search-registries" = [ "docker.io" ];
  };
}
