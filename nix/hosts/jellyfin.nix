{ pkgs, ... }:

{
  imports = [ ../container.nix ];

  networking.hostName = "jellyfin";

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };

  # Optional: hardware transcoding on an Intel GPU. Uncomment this block, and
  # the "gpu" device in opentofu/container-jellyfin.tf.
  # hardware.graphics = {
  #   enable = true;
  #   extraPackages = [
  #     # Check for correct packages for your GPU and transcoding.
  #     pkgs.intel-media-driver
  #     pkgs.intel-compute-runtime-legacy1 # OpenCL for HDR, older Intel GPUs only
  #   ];
  # };
  #
  # # Lets Jellyfin use the GPU
  # users.users.jellyfin.extraGroups = [ "render" ];

  # Fixed ID for the jellyfin user, so that the container can access the media share.
  users.users.jellyfin.uid = 900;
  users.groups.jellyfin.gid = 900;
}