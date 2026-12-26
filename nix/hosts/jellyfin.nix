{
  imports = [ ../container.nix ];

  networking.hostName = "jellyfin";

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };

  # Fixed ID for the jellyfin user, so that the container can access the media share.
  users.users.jellyfin.uid = 900;
  users.groups.jellyfin.gid = 900;
}