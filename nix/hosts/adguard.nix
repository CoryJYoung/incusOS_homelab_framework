{
  imports = [ ../container.nix ];

  networking.hostName = "adguard";

  services.adguardhome = {
    enable = true;
    openFirewall = true;
  };
}