# 🧭 Decisions

## 🧱 Structure

- 📚 The repo is a base, not a machine: it exports `nixosModules` and a flake template.
- 🏠 Each VM has its own flake in `/etc/nixos`, with nix-vm as an input.
- 📍 `/etc/nixos` is root-owned and a local git repo with no remote; `nixos-rebuild switch` needs no arguments.
- ✍️ A VM's own changes go in its `configuration.nix`; the repo is never edited from a VM.
- 🧩 One file per feature in `modules/features`, holding both its NixOS and home-manager parts, toggled by `nix-vm.<feature>.enable`.
- 🎛️ Profiles turn features on with `mkDefault`, so a VM can turn any off; for now there is one, `development`.
- 🖥️ One module per desktop: `xfce`, `kde`, `gnome`, `i3`.
- 🪟 i3 is the light desktop: X11 runs well in VirtualBox, while Wayland compositors like Hyprland need real 3D acceleration. home-manager writes its config (default keys on Win), with dmenu, Alacritty, feh for the wallpaper and PCManFM, the lightest GTK file manager; i3 itself splits the screen, so no tmux.
- 📊 polybar replaces i3bar: one process with built-in modules only, no scripts. Workspaces come from EWMH (`internal/xworkspaces`), so nixpkgs' cached polybar works without i3 support. No compositor, so no rounded or floating bar. One layout; colors are a `nix-vm.polybar.colors` option.
- 🪶 No flake-parts: a plain flake is enough for one system and a few outputs.

## 📌 Reproducibility

- 🔒 `flake.lock` is in git: every VM starts from the same pinned versions.
- 🔄 Updates are deliberate: `nix flake update` in the repo, test, commit; each VM follows with `nix flake update nix-vm`.
- ✅ CI (GitHub Actions, `cachix/install-nix-action`) runs `nix flake check --no-build` on every pull request and push to `main`; it evaluates, it does not build.
- 🧪 install.sh locks the VM's flake before installing, so Nix never sees it change mid-install.
- 🔧 Hardware comes from `nixos-generate-config --no-filesystems`, kept in the VM's `/etc/nixos`; no `--impure`.
- 💽 disko partitions the disk from `modules/disk.nix`.
- 📅 `stateVersion` lives in each VM's `configuration.nix`: set at install, never changed.
- 🏷️ Track stable (`nixos-26.11`, `release-26.11`); on each NixOS release, bump both and the template's `stateVersion`.
- 🤖 The one exception: Claude Code and Cursor come from a `nixpkgs-unstable` input, through an overlay, to stay close to their fast upstream releases. Still pinned in `flake.lock`; nixpkgs turns off their self-updaters. Not the official installers, which update outside the lock.

## 🖥️ VMs

- 🧊 VMs are disposable: nothing machine-specific lives in this repo.
- 🥾 BIOS only: GPT with a BIOS boot partition for GRUB, root and 4 GiB swap on `/dev/sda`.
- 🪪 install.sh asks for the hostname (`nix-vm` by default) and writes it to the VM's `flake.nix`, which names its configuration after it; the user is always `licaza`.
- 🛡️ VMs are isolated from the host: no shared clipboard, drag and drop or folders.
- 📦 Guest Additions are on, since `nixos-generate-config` enables them on VirtualBox.

## 🧰 Tools

- 🏠 home-manager as a NixOS module, only for per-user settings: zsh, user folders, and i3 and polybar.
- 🖱️ Each desktop keeps its own mouse cursor (Breeze on KDE, Adwaita on GNOME). Only i3, which has none, gets Adwaita, set on its root window with `xsetroot` at startup, since `none+i3` never runs `~/.xsession`.
- 📧 The git identity is set system-wide (`/etc/gitconfig`), so `sudo git` commits in `/etc/nixos` carry it too.
- 📁 Doom and p10k configs are plain files copied once to `~/.config/doom` and `~/.p10k.zsh`.
- 🧠 Doom uses tree-sitter but no LSP; language tooling comes from each project's flake.
- 🧩 VS Code is installed only; extensions and settings are unmanaged.
- 🤖 Claude Code is opt-in (`nix-vm.claudeCode.enable`, commented out in the template), not in the profile. Its `CLAUDE.md`, `settings.json`, the `batch-limit` hook, the `docs-gardener` agent and the `handoff` skill are copied to `~/.claude` on the first rebuild that finds each file missing, so Claude and the user can edit them; credentials, memory and plugins stay out of the repo, and each VM logs in once.
- 🖱️ Cursor is opt-in the same way (`nix-vm.cursor.enable`); like VS Code, its settings and extensions are unmanaged.
- 🧹 Weekly Nix GC (older than 7 days), store optimisation and Docker auto-prune, unused images included (`--all`).

## 🔐 Privacy

- 🔒 No secrets in this repo; the user password is set during install.
- 📧 The git identity (name and email) is public on purpose.
