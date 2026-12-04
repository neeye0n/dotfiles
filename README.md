# dotfiles

Created to support my distrohopping tendencies. All configuration files are already provided in this repository.

## Manual Installation & Prerequisites

Assuming these dotfiles have already been applied (via chezmoi), complete the following steps before running `sudo .scripts/setup-all.sh`.

### 1. OpenRGB & SMBus Access

1. Install OpenRGB from the official repositories:

   ```bash
   sudo pacman -S openrgb
   ```

2. Configure SMBus access by following the upstream documentation:
   - [OpenRGB SMBus Access Documentation](https://gitlab.com/CalcProgrammer1/OpenRGB/-/blob/master/Documentation/SMBusAccess.md)

3. Add the following kernel parameter to your bootloader configuration.

   ```text
   acpi_enforce_resources=lax
   ```

4. Reboot

### 2. Noctalia, Greeter & Matugen

Ensure the following packages are installed prior to running the setup scripts (their configuration files are already included in this repo):

- **noctalia**
- **noctalia-greeter**
- **matugen**

### 3. Quickshell & Overview Setup

1. Install `quickshell-git` from [AUR](https://aur.archlinux.org/packages/quickshell-git):

   ```bash
   yay -S quickshell-git
   ```

2. Clone or install [quickshell-overview](https://github.com/Shanu-Kumawat/quickshell-overview/tree/main).

3. Copy `quickshell-overview.qml` directly from the cloned `quickshell-overview` repository into `~/.config/matugen/templates/` so `matugen` generates `~/.config/quickshell/overview/common/Appearance.colors.qml`.

4. Symlink the generated color configuration to the system-wide XDG path:

   ```bash
   sudo mkdir -p /etc/xdg/quickshell/overview/common
   sudo ln -sf ~/.config/quickshell/overview/common/Appearance.colors.qml /etc/xdg/quickshell/overview/common/Appearance.colors.qml
   ```

Post-Install Scripts

Once the manual prerequisites above are completed, run the provided helper scripts to finish configuring system services.

1. Run the root setup scripts:

   ```bash
   sudo .scripts/setup-all.sh
   ```
