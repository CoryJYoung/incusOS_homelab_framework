# Homelab framework for IncusOS

A starting point for running your own services at home, written as code you can
read, copy and change.

[OpenTofu](https://opentofu.org) creates the machines on your
[IncusOS](https://linuxcontainers.org/incus-os/) server, and
[NixOS](https://nixos.org) runs inside the VMs and system containers. There are
two working examples of each kind of machine:

| Service | What it is | Kind | Web page |
|---|---|---|---|
| Uptime Kuma | Alerts you when something is down | OCI (Docker) container | `http://<ip>:3001` |
| FreshRSS | News feed reader | OCI (Docker) container | `http://<ip>` |
| Jellyfin | Films, shows and music | System container | `http://<ip>:8096` |
| AdGuard Home | Blocks ads and trackers | System container | `http://<ip>:3000` |
| Forgejo | Git hosting | VM | `http://<ip>:3000` |
| Immich | Photo library | VM | `http://<ip>:2283` |

Every service has its own files and its own storage. You can delete one
without affecting the others.

This is a base to build on, not a finished setup. HTTPS, backups, a reverse
proxy and single sign-on are not included.

## Before you start

You need:

- An IncusOS server with its storage pools already set up. To run all six
  services, allow about 12 GB of memory.
- An x86-64 Linux computer with [Nix](https://nixos.org/download/) and
  [flakes](https://wiki.nixos.org/wiki/Flakes) turned on.
- The `incus` command on that computer, already connected to your server.
  `incus list <server>:` should work.
- An SSH key.
- The `instances` role on your server's network port, so your machines join
  your home network. See the
  [IncusOS network docs](https://linuxcontainers.org/incus-os/docs/main/reference/system/network/).
  When it is on, `incus network list <server>:` shows the port as a `bridge`.

## Set it up

**1. Get the code and the tools.**

```bash
git clone https://github.com/CoryJYoung/incusOS_homelab_framework.git
cd incusOS_homelab_framework
nix develop
```

`nix develop` opens a shell with everything this project needs. Run the
remaining commands inside it.

**2. Add your SSH key.** Replace everything in `nix/authorized_keys` with your
own **public** key. Anyone whose key is in this file can log in to your NixOS
machines as administrator.

**3. Describe your server.**

```bash
cp opentofu/terraform.tfvars.example opentofu/terraform.tfvars
```

| Setting | What to put | Where to find it |
|---|---|---|
| `incus_remote` | Your server's name | `incus remote list` |
| `incus_address` | Its address, ending in `:8443` | `incus remote list` |
| `lan_bridge` | The network port with the `instances` role | `incus network list <server>:` |
| `config_pool` | Pool for settings and databases, ideally an SSD | `incus storage list <server>:` |
| `bulk_pool` | Pool for photos and media | `incus storage list <server>:` |

With only one pool, use it for both.

**4. Choose your services.** For any you don't want, delete both of its files in
`opentofu/` now, before anything exists. For example, `vm-immich.tf` and
`data-immich.tf`.

**5. Create the machines.**

```bash
cd opentofu
tofu init
tofu plan
tofu apply
cd ..
```

Read the plan before you type `yes`. At the end, OpenTofu prints each machine's
IP address. `tofu output` shows them again.

**Uptime Kuma and FreshRSS are now ready to open.** The other four are still
empty NixOS machines.

**6. Install the NixOS services.** Do this for `jellyfin`, `adguard`, `forgejo`
and `immich`, one at a time:

```bash
nixos-rebuild switch --flake .#jellyfin --target-host root@<ip>
incus restart <server>:jellyfin
```

If a VM reports a failed service the first time, restart it and run the first
command again. Its data disk was only just connected.

**7. Finish in the browser.** Open each service and create your account
straight away, because the first person to do so usually becomes the
administrator.

**8. Keep the addresses from changing.** Each machine has a fixed MAC address,
the `hwaddr` line in its file. Reserve an IP for it in your router's DHCP settings.

## Everyday changes

| To | Do this |
|---|---|
| Change a NixOS service | Edit `nix/hosts/<name>.nix`, then run its `nixos-rebuild` command |
| Update an OCI service | Change the version in its `image` line, then `tofu apply` |
| Update the NixOS services | `nix flake update`, then run `nixos-rebuild` for each one |
| Change CPU or memory | Edit the `limits` in its `opentofu/` file, then `tofu apply` |

## Remove a service

1. Delete its machine file, such as `opentofu/vm-immich.tf`.
2. For a NixOS service, also delete `nix/hosts/<name>.nix` and its line in
   `flake.nix`.
3. In `opentofu/`, run `tofu plan`. Check that it only destroys that one
   machine, then run `tofu apply`.

Its data is kept. Put the files back and deploy again, and the service picks up
where it left off.

> [!WARNING]
> **Deleting a `data-<name>.tf` file erases that service's data** the next time
> you apply. The setting that protects the data is inside that file, so it goes
> too. Only do this when you want the data gone.

Kept data is not a backup. If the disk fails, it is lost.

## Add a service

1. Copy the files of the closest example: an `oci-`, `container-` or `vm-` file
   and its `data-` file. For NixOS, copy its `nix/hosts/` file too.
2. Change every name, and give it a `hwaddr` that nothing else uses.
3. For NixOS, add a line to `flake.nix` and look up the settings in the
   [NixOS option search](https://search.nixos.org/options).
4. Run `git add .`, because Nix ignores files git doesn't know about.
5. Run `tofu plan`, then deploy it as above.

## How it is organized

```
flake.nix             the tools, and one line per NixOS machine
nix/
  authorized_keys     your public SSH key
  common.nix          settings for every NixOS machine
  container.nix       what system containers need
  vm.nix              what VMs need
  hosts/              one file per NixOS service
opentofu/
  base.tf             network and disk settings every machine shares
  providers.tf        the connection to your server
  variables.tf        the settings you fill in
  oci-*.tf            OCI containers
  container-*.tf      system containers
  vm-*.tf             virtual machines
  data-*.tf           each service's storage
```

OpenTofu records what it created in `opentofu/terraform.tfstate`. Git ignores
that file, so keep a copy somewhere safe.

## Good to know

- **Forgejo** thinks its address is `localhost`, so the links and clone
  addresses it shows are wrong until you set `services.forgejo.settings.server`.
  Anyone on your network can also register an account.
- **AdGuard Home** isn't blocking anything yet. Its DNS port is closed until you
  open port 53 in `nix/hosts/adguard.nix` and point your devices at it.

## License

[MIT](LICENSE)