# macOS Dotfiles

[Languages / Langues](README.md) · [Français](README.fr.md) · English

Development configuration for Apple Silicon Macs. The repository includes
configuration files and an installer that checks for conflicts before creating
symlinks.

## Screenshots

Edited screenshots with fictional examples.

![Terminal and Powerlevel10k](docs/screenshots/terminal.png)

![LazyVim dashboard](docs/screenshots/neovim.png)

![Lua editing in Neovim](docs/screenshots/neovim-editor.png)

![File navigation in Yazi](docs/screenshots/yazi.png)

![Git diff in Lazygit](docs/screenshots/lazygit.png)

## Installation

### Prerequisites

This configuration targets Apple Silicon Macs with Homebrew in `/opt/homebrew`.

- Install Git and Homebrew. Check that `git` and `brew` are available in your
  terminal.
- Install Oh My Zsh in `~/.oh-my-zsh` so `.zshrc` can load it.
- Install Visual Studio Code in `/Applications` and make sure `code` is
  available before running the installer. To add it to your PATH, run
  **Shell Command: Install 'code' command in PATH** from the VS Code Command
  Palette and open a new terminal.

### Install the dotfiles

Clone the repository into a directory of your choice. Zsh aliases such as
`dotfiles`, `dot`, and `brewfile` find the repository via the symlink at
`~/.zsh_aliases`. The example below uses `~/dotfiles`.

```bash
git clone https://github.com/pjchariol/macos-dotfiles-public.git ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

The installer installs the packages and VS Code extension listed in
`Brewfile` and creates symlinks for Git, Zsh, Yazi, Lazygit, and Neovim.

If the installer finds conflicting configuration files, it lists their paths
and stops before installing anything. Move those files to a backup directory
and run the installer again.

Open a new terminal or run `source ~/.zshrc` after installation.

### Git identity

The installer keeps an existing `~/.gitconfig.local`. If the file is missing,
it offers to create it with your Git name and email. If you decline, it copies
the example file so you can fill it in later.

```ini
[user]
    name = Your Name
    email = your.email@example.com
```

The file lives in your home directory, outside the repository.

## Dependencies

The [Brewfile](Brewfile) installs the following tools as part of the standard
setup. Install Git, Homebrew, Oh My Zsh, and VS Code first.

- Terminal and navigation · Powerlevel10k, Zsh Autocomplete,
  Zsh Autosuggestions, Zsh Syntax Highlighting, FZF, Zoxide, Bat, and Eza.
- Editing and search · Neovim, Lazygit, Yazi, fd, ripgrep, jq, and the Rosé Pine
  extension for VS Code.
- Runtimes and previews · Node.js, Python 3.11, FFmpeg, ImageMagick, Poppler,
  and 7-Zip.

### Optional tools

- Install Nmap with `brew install nmap` to use `netdevices` and `netbaseline`.
- iTerm2 lets you use the included color preset.
- NVM manages multiple Node.js versions. Zsh loads it from Homebrew or
  `NVM_DIR` (default: `~/.nvm`) when present.
- Zsh uses OpenJDK 25 when installed through Homebrew. The `rars` alias needs
  a `java` command and a separate `~/rars-1.7.jar` file.
- OPAM loads only if its initialization script exists.

## Tools and configuration

### Homebrew

The tracked `Brewfile` lists the dependencies for this setup. To export your
Mac's software inventory, run `bash ./brew.sh` from the repository or use the
`brewfile` alias. The script writes outside the repository, to
`~/.local/state/dotfiles/Brewfile.local`.

### Git

The Git configuration includes aliases, rebase by default when pulling,
`rerere` to reuse recorded conflict resolutions, and `zdiff3` conflict markers.

### Zsh and Powerlevel10k

Zsh configuration is split across `.zshrc`, `.zsh_aliases`, `.zsh_functions`,
and `.zsh_plugins`. The prompt shows information such as the current directory,
Git branch and status, and command duration.

Run `netinfo` to show the default route’s interface, gateway, and IP addresses.
It also shows the IPv4 subnet when the netmask is available. The command reads
local macOS settings without probing the network. With a VPN, the interface
shown may be the tunnel.

On a network you manage or have permission to check, run `netdevices`.
It displays the subnet and asks for confirmation before running Nmap host
discovery without a port scan. It requires a single IPv4 address on the
default Wi-Fi or Ethernet interface and limits discovery to private subnets
of up to 256 addresses. It stops if it detects an IPv4 tunnel route.
The Mac always appears in the summary, even if Nmap omits it. Other devices
appear only if they respond to discovery probes.

`netdevices` uses ARP requests by default and may prompt for your Mac password
through `sudo`. `netdevices --arp` works the same way.
`netdevices --no-sudo` uses Nmap discovery without elevated privileges.

`netdevices` shows the Nmap result, then groups known devices and devices
still to identify. It recognizes the Mac and gateway by IP and shows other
devices’ MAC addresses when provided by Nmap or the ARP cache. To name an
identified device, use the MAC address shown by your router or the device.

```zsh
netdevices label 02:00:00:00:00:01 "Living room Chromecast"
```

Labels stay local in `~/.local/state/dotfiles/netdevices/`. They follow
the MAC address when the IP changes. If a private Wi-Fi address rotates,
label the new MAC. Run the same command again to change a label.
`netdevices labels` lists saved MAC addresses and names, including offline
devices, without scanning.
`netdevices modify "Old name" "New name"` renames a device in the address
book and in local baselines containing its MAC. The old name must match
exactly one entry. `netdevices unlabel "Name"` removes the name from the
address book after confirmation.

To track your home network, run `netbaseline save` and confirm to record a
baseline. It contains the latest scan and an inventory of devices identified
by MAC address. Saving keeps those devices even if they are offline. Run
the first save with your named devices online to add them to the inventory.

Run `netbaseline` or `netbaseline check` to compare. A device in the inventory
with a new IP is reported as an IP change. A new or unavailable MAC is flagged
for review, even if another MAC previously used the same IP. The current name
appears when available. Checking leaves the baseline in place.

Older baselines remain readable. Addresses saved without a MAC are flagged
for review until you save another baseline.

`netbaseline show` displays the current network’s saved baseline, including
each identified device’s last known IP, MAC address, and name. It lists
devices absent from the last scan without running Nmap or asking for `sudo`.
Use `netbaseline --no-sudo show` to view the other baseline.

`netbaseline forget MAC` removes a device from the ARP baseline after
confirmation. Use `netbaseline --no-sudo forget MAC` for the other baseline.
The name stays in `netdevices labels`. If the device responds to a later
`save` with a known name, it can rejoin the inventory.

ARP is also the default for `netbaseline`. To run without elevated privileges,
use `netbaseline --no-sudo save` followed by `netbaseline --no-sudo`. Each mode
keeps a separate baseline so it can compare results from the same probes.

Baselines live in `~/.local/state/dotfiles/netbaseline/`. The subnet and
gateway MAC address identify the baseline. If the gateway is missing from
the ARP cache, use the network normally and retry. A new address may also
come from DHCP or a device that did not respond earlier.

### iTerm2

Install iTerm2 separately. In its settings, go to **Profiles → Colors →
Color Presets**, choose **Import**, and select
[`rose-pine-moon.itermcolors`](iterm2/rose-pine-moon.itermcolors). Then choose
**Rosé Pine Moon** for your profile.

### Zoxide

After visiting a directory such as `~/Projects/example`, you can jump back
to it using part of its name.

```bash
z example
```

### FZF

Use `Ctrl + R` to search command history, `Ctrl + T` to search files, and
`Option + C` to jump to a directory.

### Yazi and Lazygit

Yazi provides file previews and opens selected files in VS Code. Lazygit
provides a terminal interface for Git. Both are styled with **Rosé Pine**.

### Visual Studio Code

The `Brewfile` installs the Rosé Pine extension. Select **Rosé Pine Moon** using
**Preferences: Color Theme** in the Command Palette.

### Neovim

The Neovim setup uses **LazyVim** and `lazy.nvim`, with the **Rosé Pine Moon**
theme, Treesitter, LSP, autocompletion, and automatic formatting.

### Bat and Eza

Bat adds syntax highlighting and line numbers when viewing files. Eza lists
files and displays directory trees.

## Customization and uninstall

Edit the configuration files in the repository to update the linked files.
Keep your Git identity in `~/.gitconfig.local` and your software inventory in
`~/.local/state/dotfiles/Brewfile.local`, outside the repository.

To uninstall, use `ls -l` to inspect the symlinks. Remove only links to this
repository and restore your backups. The links are the five Zsh files from
the repository in your home directory, `~/.gitconfig`, `~/.config/nvim`,
the three TOML files in `~/.config/yazi`, and `config.yml` in
`~/Library/Application Support/lazygit`. Keep `~/.gitconfig.local` if you plan
to reuse your Git identity. Manage Homebrew packages separately. If the script
created the Homebrew symlink for `code`, you can remove it after checking its
target.

## Automated checks

[GitHub Actions](.github/workflows/shell-checks.yml) runs ShellCheck and
`bash -n` on the Bash scripts and `zsh -n` on the five Zsh files on every push
and pull request. These checks run on Ubuntu and do not run the macOS
installer.

## Repository structure

```text
dotfiles/
├── .github/workflows/shell-checks.yml
├── .gitignore
├── docs/screenshots/
├── git/
├── iterm2/
├── lazygit/
├── nvim/
├── yazi/
├── zsh/
├── Brewfile
├── brew.sh
├── install.sh
├── README.en.md
├── README.fr.md
└── README.md
```
