{
  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;
  users.users.root.openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];

  # The NixOS version first installed.
  system.stateVersion = "26.11";
}