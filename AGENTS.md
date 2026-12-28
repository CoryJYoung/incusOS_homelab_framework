# Instructions for coding agents

A starter for running a homelab on IncusOS. OpenTofu creates the instances;
NixOS runs inside the VMs and system containers. See `README.md` for setup.

## Layout

| Path | What it does |
|---|---|
| `opentofu/oci-*.tf`, `container-*.tf`, `vm-*.tf` | One instance per file; the prefix is its kind |
| `opentofu/data-<name>.tf` | That service's storage volumes |
| `opentofu/base.tf`, `providers.tf`, `variables.tf` | Shared by every service |
| `nix/hosts/<name>.nix` | What runs inside one NixOS machine |
| `nix/container.nix`, `vm.nix`, `common.nix` | Shared by the NixOS machines |
| `flake.nix` | Dev shell, plus one line per NixOS machine |

## Rules

- **Never delete, rename or empty a `data-*.tf` file, or remove
  `prevent_destroy`, unless the user asks to erase that data.** The protection
  is inside the file, so it disappears with it and the next apply destroys the volumes.
- Get the user's approval before `tofu apply`, `tofu destroy`,
  `nixos-rebuild switch`, or any `incus` command that changes something. Show
  the plan first, and stop if it lists anything unexpected.
- Never deploy without the user's real public key in `nix/authorized_keys`.
  Password login is off, so a wrong key locks them out of SSH.
- Never commit `terraform.tfvars`, state files, or real addresses.
- Services stay independent: no service file may refer to another service.
- Keep files flat and explicit. Do not add modules, loops or generated files
  unless asked.

## Commands

Run `nix develop` in the repository root first; it provides the tools.

```bash
# Checks that change nothing
nix flake check                      # from the root
cd opentofu && tofu fmt -check && tofu validate && tofu plan

# Deploy (needs approval)
tofu apply                           # from opentofu/
nixos-rebuild switch --flake .#<name> --target-host root@<ip>   # from the root
```

OCI containers need only `tofu apply`. NixOS machines need both, then an
`incus restart` after their first deploy.

## Adding a service

Copy the closest existing service of the same kind, then:

1. Name volumes `<name>_config` and `<name>_<bulk>`, with underscores. Put them
   in `data-<name>.tf` with `prevent_destroy`. Use `var.config_pool` for
   settings and databases, `var.bulk_pool` for large files.
2. Give it an unused `hwaddr`. Search `opentofu/` for the ones in use.
3. Pin OCI images to an exact version, never `latest`.
4. For NixOS, add `nix/hosts/<name>.nix` and its line in `flake.nix`, then
   `git add` them. Flakes cannot see untracked files.
5. Add an `<name>_ip` output, and a row to the table in `README.md`.

## Things that are easy to get wrong

- **VM databases use a block volume** (`content_type = "block"`, a `size`, and
  no `path` on the device). Incus mounts shared folders in a VM only after
  startup has begun, which is too late for a database. NixOS mounts the disk as
  `/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_incus_<device name>`.
- **Shared folders in a VM** need a `path` in OpenTofu and a `virtiofs` entry in
  NixOS whose `device` is `incus_<device name>`.
- **Fix the user ID** of any service that keeps files on a volume, or a rebuilt
  machine may be unable to read them. NixOS does not change the ID of a user
  that already exists, so set it before the first deploy. Immich uses 995/994
  rather than 900 because its files already had those IDs. AdGuard Home is
  the exception: systemd assigns its user.
- **NixOS VMs** need `"security.secureboot" = "false"`.
- **A VM's first deploy** can report a failed service because its data disk was
  only just mounted. Restart it and deploy again before looking deeper.
- **`ignore_changes = [image, file]`** is deliberate: a new stock image must not
  replace a running machine.
- **`flake.lock` is shared** by all NixOS machines, but each one changes only
  when it is next deployed.
