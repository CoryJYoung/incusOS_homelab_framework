{
  imports = [ ../vm.nix ];

  networking.hostName = "immich";

  services.immich = {
    enable = true;
    openFirewall = true;
    host = "0.0.0.0";
  };

  fileSystems."/var/lib/postgresql" = {
    device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_incus_config";
    fsType = "ext4";
    autoFormat = true; # only formats a disk that is still blank
  };

  fileSystems."/var/lib/immich" = {
    device = "incus_photos";
    fsType = "virtiofs";
  };

  users.users.immich.uid = 995;
  users.groups.immich.gid = 994;
}