{
  imports = [ ../vm.nix ];

  networking.hostName = "forgejo";

  services.forgejo = {
    enable = true;
  };

  networking.firewall.allowedTCPPorts = [ 3000 ];

  users.users.forgejo.uid = 900;
  users.groups.forgejo.gid = 900;

  fileSystems."/var/lib/forgejo" = {
    device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_incus_config";
    fsType = "ext4";
    autoFormat = true; # only formats a disk that is still blank
  };
}